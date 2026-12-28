import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jcf_mobile/features/certificates/certificate_models.dart';
import 'package:jcf_mobile/features/downloads/downloads_repository.dart';
import 'package:jcf_mobile/features/support/support_models.dart';

/// Help, data requests, downloads and certificates read the JIVA API
/// (`support…`, `me/privacy…`, `me/downloads/check`, `me/certificates…`,
/// `certificates/verify/…`): the paths called, what is sent, and how the
/// answers become the app's models.

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.routes);

  /// "METHOD path" → (status, body).
  final Map<String, (int, Object)> routes;
  final bodies = <String, Object?>{};
  final queries = <String, Map<String, dynamic>>{};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final key =
        '${options.method} ${options.uri.path.replaceFirst('/v1/', '')}';
    bodies[key] = options.data;
    queries[key] = options.queryParameters;
    final (status, body) = routes[key] ?? (404, const {'detail': 'No.'});
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

(Dio, _FakeAdapter) _dio(Map<String, (int, Object)> routes) {
  final adapter = _FakeAdapter(routes);
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/v1/'))
    ..httpClientAdapter = adapter;
  return (dio, adapter);
}

Map<String, dynamic> _privacyRequest(String status) => {
  'id': '019b-req',
  'kind': 'DELETION',
  'status': status,
  'created_at': '2026-12-28T10:00:00Z',
  'completed_at': null,
  'due_by': '2027-01-27T10:00:00Z',
  'grace_ends_at': '2027-01-04T10:00:00Z',
  'note': '',
};

void main() {
  test('support, the FAQ and votes use JIVA paths and ids', () async {
    final (dio, adapter) = _dio({
      'GET support': (
        200,
        {
          'channels': {'whatsapp': '+233200000000', 'email': '', 'phone': ''},
          'office_days': [1, 2, 3],
          'office_opens': '09:00',
          'office_closes': '17:00',
          'about': {
            'centres': 4,
            'teachings': 120,
            'languages': 2,
            'website': 'https://jcf.example',
            'story_url': '',
            'social': [],
          },
          'centre': {
            'id': '019b-centre',
            'name': 'Accra',
            'phone': '',
            'email': '',
            'whatsapp_link': '',
          },
        },
      ),
      'GET support/faq': (
        200,
        {
          'language': 'en',
          'fallback': true,
          'results': [
            {
              'id': '019b-faq',
              'category': 'ACCOUNT',
              'question': 'How?',
              'answer': 'Like this.',
            },
          ],
        },
      ),
      'POST support/faq/019b-faq/helpful': (204, const {}),
    });
    final repo = SupportRepository(dio);
    final info = await repo.info();
    expect(info.whatsapp, '+233200000000');
    expect(info.officeDays, [1, 2, 3]);
    expect(info.centre!.id, '019b-centre');
    final faq = await repo.faq(query: 'how', category: 'account');
    expect(adapter.queries['GET support/faq'], {
      'q': 'how',
      'category': 'ACCOUNT',
    });
    expect(faq.fallback, isTrue);
    expect(faq.entries.single.category, 'account');
    await repo.faqHelpful('019b-faq', true);
    expect(adapter.bodies['POST support/faq/019b-faq/helpful'], {
      'helpful': true,
    });
  });

  test(
    'a report goes in capitals, with the screenshot uploaded first',
    () async {
      final report = {
        'id': '019b-rep',
        'reference': 'JCF-PR-000012',
        'category': 'BROKEN',
        'details': 'It froze',
        'status': 'OPEN',
        'created_at': '2026-12-28T10:00:00Z',
        'reply': '',
        'replied_at': null,
      };
      final (dio, adapter) = _dio({
        'POST support/problems/screenshot': (
          200,
          {
            'key': 'problem-screenshots/p/s.jpg',
            'upload_url': 'https://r2.test/b/problem-screenshots/p/s.jpg?X=1',
            'expires_in': 900,
          },
        ),
        'PUT /b/problem-screenshots/p/s.jpg': (200, const {}),
        'POST support/problems': (201, report),
        'GET support/problems': (
          200,
          [
            {...report, 'status': 'RESOLVED', 'reply': 'Fixed.'},
          ],
        ),
      });
      final repo = SupportRepository(dio);
      final sent = await repo.report(
        ProblemReportDraft(
          category: ProblemCategory.broken,
          details: ' It froze ',
          screenshot: Uint8List.fromList([9, 9]),
        ),
      );
      expect(sent.id, '019b-rep');
      expect(sent.category, 'broken');
      expect(adapter.bodies['POST support/problems'], {
        'category': 'BROKEN',
        'details': 'It froze',
        'include_context': false,
        'screenshot_key': 'problem-screenshots/p/s.jpg',
      });
      final mine = await repo.myReports();
      expect((mine.single.status, mine.single.reply), ('resolved', 'Fixed.'));
    },
  );

  test('a guest screenshot is refused as screenshots being off', () async {
    final (dio, _) = _dio({
      'POST support/problems/screenshot': (401, const {'detail': 'No.'}),
    });
    await expectLater(
      SupportRepository(dio).report(
        ProblemReportDraft(
          category: ProblemCategory.other,
          details: 'x',
          screenshot: Uint8List.fromList([1]),
        ),
      ),
      throwsA(
        isA<SupportRejected>().having((e) => e.code, 'code', 'screenshots_off'),
      ),
    );
  });

  test('data requests use me/privacy and read lower-case statuses', () async {
    final (dio, adapter) = _dio({
      'GET me/privacy': (
        200,
        {'data_export': null, 'account_deletion': _privacyRequest('PENDING')},
      ),
      'POST me/privacy/data-export': (
        201,
        {..._privacyRequest('PENDING'), 'kind': 'EXPORT'},
      ),
      'POST me/privacy/account-deletion': (201, _privacyRequest('PENDING')),
      'POST me/privacy/account-deletion/cancel': (
        409,
        {'detail': 'The office has already started.'},
      ),
    });
    final repo = SupportRepository(dio);
    final status = await repo.privacy();
    expect(status.dataExport, isNull);
    expect(status.accountDeletion!.isPending, isTrue);
    expect(status.accountDeletion!.id, '019b-req');
    expect((await repo.requestExport()).isOpen, isTrue);
    await repo.requestDeletion(reason: ' moving ');
    expect(adapter.bodies['POST me/privacy/account-deletion'], {
      'confirm': true,
      'reason': 'moving',
    });
    await expectLater(
      repo.cancelDeletion(),
      throwsA(
        isA<SupportRejected>().having((e) => e.code, 'code', 'not_cancellable'),
      ),
    );
  });

  test('the downloads check answers only the kinds it checked', () async {
    final (dio, adapter) = _dio({
      'POST me/downloads/check': (
        200,
        {
          'teachings': ['4'],
          'checked': ['teachings'],
          'expires_in_days': 28,
          'checked_at': '2026-12-28T10:00:00Z',
        },
      ),
    });
    final access = await DownloadsRepository(dio).check(teachings: [1, 4]);
    expect(adapter.bodies['POST me/downloads/check'], {
      'teachings': ['1', '4'],
    });
    expect(access.allows('teaching', 4), isTrue);
    expect(access.allows('teaching', 1), isFalse);
    expect(access.allows('track', 2), isNull);
  });

  test('certificates read from me/certificates; anyone can verify', () async {
    final cert = {
      'code': 'JCF-C-2026-0001',
      'kind': 'COURSE',
      'title': 'Grounding',
      'context_title': '',
      'holder_name': 'Ama Mensah',
      'level': null,
      'course_slug': 'grounding',
      'issued_at': '2026-12-28T10:00:00Z',
      'status': 'REVOKED',
      'revoked_at': '2026-12-29T10:00:00Z',
      'verify_url': 'https://jcf.example/verify/JCF-C-2026-0001',
    };
    final (dio, _) = _dio({
      'GET me/certificates': (
        200,
        {
          'results': [cert],
          'next_level': {
            'level': 'BEGINNER',
            'number': 1,
            'title': 'Beginner',
            'percent': 40,
          },
        },
      ),
      'GET me/certificates/JCF-C-2026-0001': (200, cert),
      'GET certificates/verify/JCF-C-2026-0001': (
        200,
        {
          'code': 'JCF-C-2026-0001',
          'status': 'VALID',
          'holder_name': 'Ama Mensah',
          'title': 'Grounding',
          'context_title': '',
          'issued_at': '2026-12-28T10:00:00Z',
        },
      ),
    });
    final repo = CertificatesRepository(dio);
    final list = await repo.list();
    final c = list.results.single;
    expect(c.kind, CertificateKind.course);
    expect(c.isRevoked, isTrue);
    expect(c.seriesSlug, 'grounding');
    expect((list.nextLevel!.number, list.nextLevel!.percent), (1, 40));
    expect((await repo.detail('JCF-C-2026-0001')).holderName, 'Ama Mensah');
    final check = await repo.verify('JCF-C-2026-0001');
    expect(check.outcome, VerificationOutcome.valid);
    final missing = await repo.verify('JCF-C-2020-9999');
    expect(missing.outcome, VerificationOutcome.notFound);
  });
}
