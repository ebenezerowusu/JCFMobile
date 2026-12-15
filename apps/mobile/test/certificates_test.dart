import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/certificates/certificate_models.dart';
import 'package:jcf_mobile/features/certificates/certificate_routes.dart';
import 'package:jcf_mobile/features/certificates/certificate_services.dart';
import 'package:jcf_mobile/features/more/quick_actions_screen.dart';
import 'package:jcf_mobile/features/practice/journey_models.dart';
import 'package:jcf_mobile/features/practice/practice_routes.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

// ---------------------------------------------------------------------------
// Fakes
// ---------------------------------------------------------------------------

class _FakeAuth extends AuthController {
  _FakeAuth(this.member);

  final Member? member;

  @override
  Future<Member?> build() async => member;
}

const _member = Member(
  id: '3',
  fullName: 'Kwame Boateng',
  email: 'kwame@example.com',
  phone: '+233200000003',
  isMember: true,
  isStudent: true,
);

const _url = 'https://www.jancosmicfoundation.org/verify/JCF-C-2026-0418';

Map<String, dynamic> _cert({
  String code = 'JCF-C-2026-0418',
  String kind = 'level',
  String title = 'Level 1 · Grounding',
  String context = 'InnerSpace Programme',
  String status = 'valid',
  String issued = '2026-09-12T10:00:00Z',
}) => {
  'code': code,
  'kind': kind,
  'title': title,
  'context_title': context,
  'holder_name': 'Kwame Boateng',
  'level_number': kind == 'level' ? 1 : null,
  'module_id': kind == 'level' ? 1 : null,
  'series_slug': 'innerspace-journey',
  'issued_at': issued,
  'status': status,
  'revoked_at': status == 'revoked' ? '2026-11-01T10:00:00Z' : null,
  'verify_url': 'https://www.jancosmicfoundation.org/verify/$code',
};

final _listJson = <String, dynamic>{
  'results': [
    _cert(
      code: 'JCF-C-2026-0419',
      kind: 'course',
      title: 'Awareness Foundations',
      context: '',
      issued: '2026-10-28T10:00:00Z',
    ),
    _cert(),
    _cert(
      code: 'JCF-C-2026-0007',
      title: 'Level 0 · Old',
      status: 'revoked',
      issued: '2026-03-01T10:00:00Z',
    ),
  ],
  'next_level': {
    'id': 2,
    'number': 2,
    'title': 'Awareness & Balance',
    'percent': 68,
  },
};

class FakeCertificatesRepo extends CertificatesRepository {
  FakeCertificatesRepo() : super(Dio());

  Map<String, dynamic> listJson = _listJson;
  final details = <String, Map<String, dynamic>>{
    'JCF-C-2026-0418': _cert(),
    'JCF-C-2026-0007': _cert(code: 'JCF-C-2026-0007', status: 'revoked'),
  };
  final verifications = <String, Map<String, dynamic>>{
    'JCF-C-2026-0418': {
      'code': 'JCF-C-2026-0418',
      'status': 'valid',
      'holder_name': 'Kwame Boateng',
      'title': 'Level 1 · Grounding',
      'context_title': 'InnerSpace Programme',
      'issued_at': '2026-09-12T10:00:00Z',
    },
    'JCF-C-2026-0007': {
      'code': 'JCF-C-2026-0007',
      'status': 'revoked',
      'holder_name': 'Ama Mensah',
      'title': 'Awareness Foundations',
      'context_title': '',
      'issued_at': '2026-03-01T10:00:00Z',
    },
  };
  final pdfCalls = <String>[];
  final verifyCalls = <String>[];
  bool failPdf = false;

  @override
  Future<CertificateList> list() async => CertificateList.fromJson(listJson);

  @override
  Future<Certificate> detail(String code) async =>
      Certificate.fromJson(details[code]!);

  @override
  Future<Uint8List> pdf(String code) async {
    pdfCalls.add(code);
    if (failPdf) throw DioException(requestOptions: RequestOptions());
    return Uint8List.fromList('%PDF-1.4'.codeUnits);
  }

  @override
  Future<CertificateVerification> verify(String code) async {
    verifyCalls.add(code);
    final json = verifications[code];
    return json == null
        ? CertificateVerification(
            code: code,
            outcome: VerificationOutcome.notFound,
          )
        : CertificateVerification.fromJson(json);
  }
}

class FakeSharing implements CertificateSharing {
  final calls = <String>[];
  final pdfs = <(int, String)>[];
  String? copied;
  String? sharedText;
  CertificateSaveResult saveResult = CertificateSaveResult.saved;

  @override
  Future<bool> sharePdf(Uint8List bytes, String fileName) async {
    calls.add('pdf');
    pdfs.add((bytes.length, fileName));
    return true;
  }

  // The image is never drawn in tests: the fake records the ask.
  @override
  Future<CertificateSaveResult> saveImage(
    CertificateImage image,
    String name,
  ) async {
    calls.add('save:$name');
    return saveResult;
  }

  @override
  Future<bool> shareImage(
    CertificateImage image,
    String name,
    String text,
  ) async {
    calls.add('image:$name');
    sharedText = text;
    return true;
  }

  @override
  Future<bool> shareLink(String text) async {
    calls.add('link');
    sharedText = text;
    return true;
  }

  @override
  Future<void> copy(String text) async => copied = text;
}

/// A camera that "sees" [next] when its button is tapped, or fails.
class FakeScanner implements CertificateScanner {
  String next = _url;
  ScannerFailure? failure;
  int settingsOpened = 0;

  @override
  Widget preview({
    required ValueChanged<String> onCode,
    required Widget Function(BuildContext, ScannerFailure) failure,
  }) {
    final fail = this.failure;
    if (fail != null) return Builder(builder: (c) => failure(c, fail));
    return Center(
      child: TextButton(
        key: const ValueKey('fake-scan'),
        onPressed: () => onCode(next),
        child: const Text('scan'),
      ),
    );
  }

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}

class _FakeJourneyRepo extends JourneyRepository {
  _FakeJourneyRepo() : super(Dio());

  @override
  Future<CompletedLevels> completed() async => CompletedLevels.fromJson({
    'has_journey': true,
    'results': [
      {
        'id': 1,
        'number': 1,
        'title': 'Grounding',
        'completion_id': 41,
        'completed_at': '2026-09-12T10:00:00Z',
        'lessons_done': 12,
        'practice_days': 31,
        'reflections_done': 4,
        'certificate_code': 'JCF-C-2026-0418',
        'certificate_status': 'valid',
      },
      {
        'id': 5,
        'number': 2,
        'title': 'Older',
        'completion_id': 42,
        'completed_at': '2026-10-12T10:00:00Z',
      },
    ],
    'next': null,
  });

  @override
  Future<StudentProgress> progress() async => StudentProgress.fromJson({
    'has_enrolment': true,
    'has_journey': true,
    'reason': '',
    'enrolment': {
      'program_title': 'InnerSpace Programme',
      'series_title': 'InnerSpace Journey',
      'status': 'active',
      'enrolled_at': '2026-06-02T09:00:00Z',
    },
    'level_number': 2,
    'level_title': 'Awareness & Balance',
    'level_id': 2,
    'level_percent': 68,
    'level_count': 5,
    'completed_levels': <Object>[],
    'mentor': null,
  });
}

// ---------------------------------------------------------------------------
// Harness
// ---------------------------------------------------------------------------

class _World {
  final repo = FakeCertificatesRepo();
  final sharing = FakeSharing();
  final scanner = FakeScanner();

  Widget app({
    String start = certificatesRoute,
    Member? member = _member,
    double textScale = 1,
    TextDirection? direction,
    Widget? more,
  }) {
    final router = GoRouter(
      initialLocation: start,
      routes: [
        GoRoute(
          path: '/practice',
          builder: (_, _) => const Text('route:/practice'),
          routes: practiceTabRoutes(),
        ),
        ...verifyRoutes(),
        GoRoute(path: '/more', builder: (_, _) => more ?? const SizedBox()),
        GoRoute(path: '/home', builder: (_, _) => const Text('route:/home')),
      ],
    );
    return ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(() => _FakeAuth(member)),
        certificatesRepositoryProvider.overrideWithValue(repo),
        certificateSharingProvider.overrideWithValue(sharing),
        certificateScannerProvider.overrideWithValue(scanner),
        journeyRepositoryProvider.overrideWithValue(_FakeJourneyRepo()),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('en'),
        builder: (context, child) {
          Widget page = MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: true,
            ),
            child: child!,
          );
          if (direction != null) {
            page = Directionality(textDirection: direction, child: page);
          }
          return page;
        },
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }
}

void _phone(WidgetTester tester, {double width = 390, double height = 1800}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> _scrollThrough(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  final list = find.byType(Scrollable).first;
  for (var i = 0; i < 10; i++) {
    await tester.drag(list, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }
}

void main() {
  group('Certificate IDs', () {
    test('found in bare IDs and verification links, upper-cased', () {
      expect(findCertificateCode('jcf-c-2026-0418'), 'JCF-C-2026-0418');
      expect(findCertificateCode(_url), 'JCF-C-2026-0418');
      expect(
        findCertificateCode('https://api.example.org/verify/JCF-C-2026-0418/'),
        'JCF-C-2026-0418',
      );
      expect(findCertificateCode('  JCF-C-2026-12345 '), 'JCF-C-2026-12345');
      expect(findCertificateCode('https://example.org/'), isNull);
      expect(findCertificateCode('JCF-2026-0418'), isNull);
    });
  });

  group('Certificates (6.19)', () {
    testWidgets('levels and courses, issued and revoked, and what is next', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app());
      await tester.pumpAndSettle();

      expect(find.text('Certificates'), findsOneWidget);
      expect(find.text('Level 1 · Grounding'), findsOneWidget);
      expect(find.text('InnerSpace Programme · Sep 12, 2026'), findsOneWidget);
      expect(find.text('Awareness Foundations'), findsOneWidget);
      expect(find.text('Course · Oct 28, 2026'), findsOneWidget);
      expect(find.text('Issued'), findsNWidgets(2));
      expect(find.text('Revoked'), findsOneWidget);
      expect(find.text('Level 2 · Awareness & Balance'), findsOneWidget);
      expect(find.text('68% complete'), findsOneWidget);
      expect(find.text('In progress'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          'Level 0 · Old, InnerSpace Programme · Mar 1, 2026, Revoked',
        ),
        findsOneWidget,
      );
      semantics.dispose();

      await tester.tap(find.text('Level 1 · Grounding'));
      await tester.pumpAndSettle();
      expect(find.text('This certifies that'), findsOneWidget);
    });

    testWidgets('none yet explains how to earn one', (tester) async {
      _phone(tester);
      final w = _World()
        ..repo.listJson = {'results': <Object>[], 'next_level': null};
      await tester.pumpWidget(w.app());
      await tester.pumpAndSettle();
      expect(find.text('No certificates yet'), findsOneWidget);
      expect(
        find.text(
          'You earn a certificate each time you complete a level of your '
          'journey or finish every lesson in a course.',
        ),
        findsOneWidget,
      );
      // Verifying works without a certificate of your own.
      await tester.tap(find.byKey(const ValueKey('certificates-verify')));
      await tester.pumpAndSettle();
      expect(find.text('Verify certificate'), findsOneWidget);
    });
  });

  group('Certificate detail (6.20)', () {
    testWidgets('the card: holder, achievement, date, ID and QR', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: certificateRoute('JCF-C-2026-0418')),
      );
      await tester.pumpAndSettle();

      expect(find.text('CERTIFICATE OF COMPLETION'), findsOneWidget);
      expect(find.text('Kwame Boateng'), findsOneWidget);
      expect(find.text('has completed'), findsOneWidget);
      expect(find.text('Level 1 · Grounding'), findsOneWidget);
      expect(find.text('of the InnerSpace Programme'), findsOneWidget);
      expect(find.text('Sep 12, 2026'), findsOneWidget);
      expect(find.text('JCF-C-2026-0418'), findsOneWidget);
      expect(find.byType(QrImageView), findsOneWidget);
      expect(find.byKey(const ValueKey('qr:$_url')), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          RegExp(
            'Kwame Boateng has completed Level 1 · Grounding.*'
            'QR code to verify this certificate',
          ),
        ),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('Download PDF gets the server PDF and hands it on', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: certificateRoute('JCF-C-2026-0418')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('certificate-pdf')));
      await tester.pumpAndSettle();
      expect(w.repo.pdfCalls, ['JCF-C-2026-0418']);
      expect(w.sharing.pdfs, [(8, 'Certificate-JCF-C-2026-0418')]);
      expect(
        find.text('Certificate-JCF-C-2026-0418.pdf is ready'),
        findsOneWidget,
      );
    });

    testWidgets('a failed PDF says so', (tester) async {
      _phone(tester);
      final w = _World()..repo.failPdf = true;
      await tester.pumpWidget(
        w.app(start: certificateRoute('JCF-C-2026-0418')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('certificate-pdf')));
      await tester.pumpAndSettle();
      expect(find.text("We couldn't get the PDF. Try again."), findsOneWidget);
      expect(w.sharing.pdfs, isEmpty);
    });

    testWidgets('a revoked certificate is marked and cannot be shared', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: certificateRoute('JCF-C-2026-0007')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('certificate-revoked')), findsOneWidget);
      expect(
        find.text(
          'Jan Cosmic Foundation has revoked this certificate. It can no '
          'longer be downloaded or shared.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('certificate-pdf')), findsNothing);
      expect(find.byKey(const ValueKey('certificate-share')), findsNothing);
    });

    testWidgets('a malformed ID in the link goes back to the list', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/practice/certificates/nope'));
      await tester.pumpAndSettle();
      expect(find.text('Level 1 · Grounding'), findsOneWidget);
      expect(find.text('This certifies that'), findsNothing);
    });
  });

  group('Download & share (6.21)', () {
    Future<_World> openSheet(WidgetTester tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: certificateRoute('JCF-C-2026-0418')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('certificate-share')));
      await tester.pumpAndSettle();
      expect(find.text('Share your certificate'), findsOneWidget);
      return w;
    }

    testWidgets('the five options', (tester) async {
      await openSheet(tester);
      for (final label in [
        'Download PDF',
        'Save as image',
        'Share image and link',
        'Copy verification link',
        'More options',
      ]) {
        expect(find.text(label), findsWidgets, reason: label);
      }
      expect(find.text('A4, ready to print'), findsOneWidget);
      expect(find.text(_url), findsOneWidget);
    });

    testWidgets('PDF from the sheet', (tester) async {
      final w = await openSheet(tester);
      await tester.tap(find.byKey(const ValueKey('share-pdf')));
      await tester.pumpAndSettle();
      expect(w.sharing.calls, ['pdf']);
    });

    testWidgets('save as image', (tester) async {
      final w = await openSheet(tester);
      await tester.tap(find.byKey(const ValueKey('share-image')));
      await tester.pumpAndSettle();
      expect(w.sharing.calls, ['save:Certificate-JCF-C-2026-0418']);
      expect(find.text('Saved to your photos'), findsOneWidget);
    });

    testWidgets('a refused photo permission says so', (tester) async {
      _phone(tester);
      final w = _World()..sharing.saveResult = CertificateSaveResult.denied;
      await tester.pumpWidget(
        w.app(start: certificateRoute('JCF-C-2026-0418')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('certificate-share')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('share-image')));
      await tester.pumpAndSettle();
      expect(
        find.text('Photo permission denied. Allow access in Settings to save.'),
        findsOneWidget,
      );
    });

    testWidgets('share the image with the link', (tester) async {
      final w = await openSheet(tester);
      await tester.tap(find.byKey(const ValueKey('share-shareImage')));
      await tester.pumpAndSettle();
      expect(w.sharing.calls, ['image:Certificate-JCF-C-2026-0418']);
      expect(
        w.sharing.sharedText,
        'My certificate from Jan Cosmic Foundation: Level 1 · Grounding. '
        'Check it here: $_url',
      );
    });

    testWidgets('copy the verification link', (tester) async {
      final w = await openSheet(tester);
      await tester.tap(find.byKey(const ValueKey('share-copyLink')));
      await tester.pumpAndSettle();
      expect(w.sharing.copied, _url);
      expect(find.text('Verification link copied'), findsOneWidget);
    });

    testWidgets('more options shares the link', (tester) async {
      final w = await openSheet(tester);
      await tester.tap(find.byKey(const ValueKey('share-more')));
      await tester.pumpAndSettle();
      expect(w.sharing.calls, ['link']);
      expect(w.sharing.sharedText, contains(_url));
    });
  });

  group('Verify (6.22)', () {
    Future<_World> scan(WidgetTester tester, String raw) async {
      _phone(tester);
      final w = _World()..scanner.next = raw;
      await tester.pumpWidget(w.app(start: verifyScannerRoute));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('fake-scan')));
      await tester.pumpAndSettle();
      return w;
    }

    testWidgets('a valid certificate shows its four public facts', (
      tester,
    ) async {
      final w = await scan(tester, _url);
      expect(w.repo.verifyCalls, ['JCF-C-2026-0418']);
      expect(find.byKey(const ValueKey('verify-valid')), findsOneWidget);
      expect(find.text('Verified'), findsOneWidget);
      expect(find.text('This certificate is genuine'), findsOneWidget);
      expect(find.text('Issued by Jan Cosmic Foundation.'), findsOneWidget);
      expect(find.text('Kwame Boateng'), findsOneWidget);
      expect(
        find.text('Level 1 · Grounding · InnerSpace Programme'),
        findsOneWidget,
      );
      expect(find.text('September 12, 2026'), findsOneWidget);
      expect(find.text('JCF-C-2026-0418'), findsOneWidget);
    });

    testWidgets('a revoked certificate says so', (tester) async {
      await scan(tester, 'JCF-C-2026-0007');
      expect(find.byKey(const ValueKey('verify-revoked')), findsOneWidget);
      expect(find.text('This certificate has been revoked'), findsOneWidget);
    });

    testWidgets('an unknown ID shows nobody\'s details', (tester) async {
      await scan(tester, 'https://example.org/verify/JCF-C-2026-9999');
      expect(find.text("We couldn't find this certificate"), findsOneWidget);
      expect(
        find.text('Check the ID JCF-C-2026-9999 and try again.'),
        findsOneWidget,
      );
      expect(find.text('Awarded to'), findsNothing);
    });

    testWidgets('a QR code that is not a certificate', (tester) async {
      final w = await scan(tester, 'https://example.org/somewhere');
      expect(
        find.text("This QR code isn't a JCF certificate."),
        findsOneWidget,
      );
      expect(w.repo.verifyCalls, isEmpty);
      expect(find.byKey(const ValueKey('fake-scan')), findsOneWidget);
    });

    testWidgets('scan another goes back to the camera', (tester) async {
      await scan(tester, _url);
      await tester.ensureVisible(
        find.byKey(const ValueKey('verify-scan-another')),
      );
      await tester.tap(find.byKey(const ValueKey('verify-scan-another')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('fake-scan')), findsOneWidget);
    });

    testWidgets(
      'typing the ID: a wrong one is explained, a right one checked',
      (tester) async {
        _phone(tester);
        final w = _World();
        await tester.pumpWidget(w.app(start: verifyScannerRoute));
        await tester.pumpAndSettle();
        final field = find.descendant(
          of: find.byKey(const ValueKey('verify-code-field')),
          matching: find.byType(TextField),
        );
        await tester.enterText(field, 'hello');
        await tester.tap(find.byKey(const ValueKey('verify-submit')));
        await tester.pumpAndSettle();
        expect(find.text('Enter an ID like JCF-C-2026-0418.'), findsOneWidget);
        expect(w.repo.verifyCalls, isEmpty);

        await tester.enterText(field, ' jcf-c-2026-0418 ');
        await tester.tap(find.byKey(const ValueKey('verify-submit')));
        await tester.pumpAndSettle();
        expect(w.repo.verifyCalls, ['JCF-C-2026-0418']);
        expect(find.text('This certificate is genuine'), findsOneWidget);
      },
    );

    testWidgets('camera refused: explains, offers Settings and typing', (
      tester,
    ) async {
      _phone(tester);
      final w = _World()..scanner.failure = ScannerFailure.permissionDenied;
      await tester.pumpWidget(w.app(start: verifyScannerRoute));
      await tester.pumpAndSettle();
      expect(find.text('Camera access is off'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('scanner-settings')));
      await tester.pumpAndSettle();
      expect(w.scanner.settingsOpened, 1);
      expect(find.byKey(const ValueKey('verify-code-field')), findsOneWidget);
    });

    testWidgets('no camera: typing still works', (tester) async {
      _phone(tester);
      final w = _World()..scanner.failure = ScannerFailure.unsupported;
      await tester.pumpWidget(w.app(start: verifyScannerRoute));
      await tester.pumpAndSettle();
      expect(find.text("The camera isn't available"), findsOneWidget);
      expect(find.byKey(const ValueKey('scanner-settings')), findsNothing);
    });

    testWidgets('a /verify/<id> link opens the result, signed out too', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: verifyResultRoute('jcf-c-2026-0418'), member: null),
      );
      await tester.pumpAndSettle();
      expect(find.text('This certificate is genuine'), findsOneWidget);
    });
  });

  group('Entry points', () {
    testWidgets('a completed level opens its certificate (6.18)', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: completedLevelsRoute));
      await tester.pumpAndSettle();
      // Only the level with an issued certificate has the button.
      expect(find.text('View certificate'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('level-certificate-1')));
      await tester.pumpAndSettle();
      expect(find.text('This certifies that'), findsOneWidget);
    });

    testWidgets('student progress links to the certificates (6.15)', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: studentProgressRoute));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('progress-certificates')),
      );
      await tester.tap(find.byKey(const ValueKey('progress-certificates')));
      await tester.pumpAndSettle();
      expect(find.text('Level 1 · Grounding'), findsOneWidget);
    });

    testWidgets('More opens Certificates for a signed-in member', (
      tester,
    ) async {
      _phone(tester, height: 1600);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: '/more', more: const QuickActionsScreen()),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Certificates'));
      await tester.tap(find.text('Certificates'));
      await tester.pumpAndSettle();
      expect(find.text('Level 1 · Grounding'), findsOneWidget);
    });
  });

  group('Small phone, large text (320×568, 1.6)', () {
    for (final (name, route, failure) in [
      ('certificates', certificatesRoute, null),
      ('certificate', certificateRoute('JCF-C-2026-0418'), null),
      ('revoked certificate', certificateRoute('JCF-C-2026-0007'), null),
      ('scanner', verifyScannerRoute, null),
      (
        'scanner, camera refused',
        verifyScannerRoute,
        ScannerFailure.permissionDenied,
      ),
      ('valid result', verifyResultRoute('JCF-C-2026-0418'), null),
      ('revoked result', verifyResultRoute('JCF-C-2026-0007'), null),
      ('not found', verifyResultRoute('JCF-C-2026-9999'), null),
    ]) {
      testWidgets('$name does not overflow', (tester) async {
        _phone(tester, width: 320, height: 568);
        final w = _World()..scanner.failure = failure;
        await tester.pumpWidget(w.app(start: route, textScale: 1.6));
        await tester.pumpAndSettle();
        await _scrollThrough(tester);
      });
    }

    testWidgets('the share sheet does not overflow', (tester) async {
      _phone(tester, width: 320, height: 568);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: certificateRoute('JCF-C-2026-0418'), textScale: 1.6),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('certificate-share')),
      );
      await tester.tap(find.byKey(const ValueKey('certificate-share')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('the certificate lays out right-to-left', (tester) async {
      _phone(tester, width: 320, height: 568);
      final w = _World();
      await tester.pumpWidget(
        w.app(
          start: certificateRoute('JCF-C-2026-0418'),
          direction: TextDirection.rtl,
        ),
      );
      await tester.pumpAndSettle();
      await _scrollThrough(tester);
    });
  });
}
