import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jcf_mobile/features/guidance/guidance_api.dart';
import 'package:jcf_mobile/features/guidance/guidance_models.dart';

import 'support/consult_fakes.dart';
import 'support/consult_harness.dart' hide open;
import 'support/consult_harness.dart' as h show app, phone, see, tapKey;
import 'support/events_fakes.dart';

Future<void> open(
  WidgetTester tester,
  String location, {
  bool loggedIn = true,
}) async {
  h.phone(tester);
  await tester.pumpWidget(h.app(location, loggedIn: loggedIn));
  await tester.pumpAndSettle();
}

/// A Dio whose every request answers [status] with [data].
Dio answering(int status, Object data) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final response = Response(
          requestOptions: options,
          statusCode: status,
          data: data,
        );
        if (status >= 400) {
          handler.reject(
            DioException(
              requestOptions: options,
              response: response,
              type: DioExceptionType.badResponse,
            ),
          );
        } else {
          handler.resolve(response);
        }
      },
    ),
  );
  return dio;
}

void main() {
  setUp(() {
    repo = FakeConsultationsRepository();
    guidance = FakeGuidanceRepository();
    drafts = MemoryGuidanceDraftStore();
    device = EventDevice(now: DateTime(2026, 12, 15, 9));
    guidance.put(guidanceRequest());
    guidance.put(
      guidanceRequest(
        id: 423,
        reference: 'G-2026-0423',
        kind: GuidanceKind.prayer,
        title: 'Prayer for my daughter’s exams',
        status: GuidanceStatus.sent,
      ),
    );
    guidance.put(
      guidanceRequest(
        id: 371,
        reference: 'G-2026-0371',
        title: 'Finding peace after my father’s passing',
        status: GuidanceStatus.answered,
      ),
    );
    // Somebody else's request: never visible to Kofi.
    guidance.put(
      guidanceRequest(
        id: 900,
        reference: 'G-2026-0900',
        title: 'Esi’s private letter',
      ),
      owner: 'esi',
    );
  });

  group('models', () {
    test('parses a thread with a reply and a suggested teaching', () {
      final r = guidanceRequestFromJiva({
        'id': '019b-1',
        'reference': 'G-2026-0001',
        'kind': 'PRAYER',
        'title': 'T',
        'status': 'WITH_MASTER',
        'created_at': '2026-12-03T21:40:00Z',
        'unread_replies': 1,
        'messages': [
          {
            'id': '019b-m1',
            'author': 'MEMBER',
            'body': 'Dear Master',
            'created_at': '2026-12-03T21:40:00Z',
          },
          {
            'id': '019b-m2',
            'author': 'MASTER',
            'body': 'Return.',
            'created_at': '2026-12-14T08:00:00Z',
            'read': false,
            'suggested_teaching': {
              'slug': 's',
              'title': 'Three Breaths',
              'duration_minutes': 12,
            },
          },
        ],
        'follow_up_of': {
          'id': '019b-7',
          'reference': 'G-2026-0007',
          'title': 'Old',
          'status': 'CLOSED',
        },
      });
      expect(r.kind, GuidanceKind.prayer);
      expect(r.status, GuidanceStatus.withMaster);
      expect(r.letter!.body, 'Dear Master');
      expect(r.replies.single.teaching!.durationMinutes, 12);
      expect(r.followUpOf!.status, GuidanceStatus.closed);
      expect(r.followUpOf!.id, '019b-7');
      expect(r.asRead().replies.single.read, isTrue);
    });

    test('another member’s thread is not found at the repository', () async {
      final repository = GuidanceRepository(
        answering(404, {'detail': 'Not found.'}),
      );
      expect(() => repository.detail('900'), throwsA(isA<GuidanceNotFound>()));
      expect(() => repository.markRead('900'), throwsA(isA<DioException>()));
    });

    test('a refusal carries the server’s code', () async {
      final repository = GuidanceRepository(
        answering(422, {
          'detail': [
            {'field': null, 'message': 'Wait', 'code': 'too_many'},
          ],
        }),
      );
      expect(
        () => repository.send(const GuidanceDraft(title: 'T', body: 'B')),
        throwsA(
          isA<GuidanceRejected>().having((e) => e.code, 'code', 'too_many'),
        ),
      );
    });

    test('drafts round-trip', () {
      const d = GuidanceDraft(
        kind: GuidanceKind.prayer,
        categoryId: '019b-c2',
        title: 'T',
        body: 'B',
      );
      final back = GuidanceDraft.fromJson(d.toJson())!;
      expect(back.kind, GuidanceKind.prayer);
      expect(back.categoryId, '019b-c2');
      // A draft saved by the old API's build kept a numeric id: dropped.
      final old = GuidanceDraft.fromJson({
        'kind': 'prayer',
        'category_id': 2,
        'follow_up_of': 7,
        'title': 'T',
        'body': 'B',
      })!;
      expect((old.categoryId, old.followUpOf, old.body), (null, null, 'B'));
      expect(back.body, 'B');
    });
  });

  group('guests', () {
    for (final path in [
      '/guidance',
      '/guidance/new',
      '/guidance/mine',
      '/guidance/418',
    ]) {
      testWidgets('are asked to sign in: $path', (tester) async {
        await open(tester, path, loggedIn: false);
        expect(find.text('Sign in to write a request'), findsOneWidget);
        expect(guidance.sent, isEmpty);
      });
    }
  });

  group('12.1 home and 12.8 my requests', () {
    testWidgets('lists only my requests, a new reply first', (tester) async {
      await open(tester, '/guidance');
      expect(
        find.text(
          'Write privately to the master for guidance or prayer. The reply comes back here.',
        ),
        findsOneWidget,
      );
      expect(find.text('Keeping steady at work'), findsOneWidget);
      expect(find.text('New reply'), findsOneWidget);
      expect(find.text('Esi’s private letter'), findsNothing);
      await h.see(
        tester,
        find.text(
          'Only you and the master’s guidance team can read your requests.',
        ),
      );
    });

    testWidgets('tabs: open, answered, closed', (tester) async {
      await open(tester, '/guidance/mine');
      expect(find.text('Open (2)'), findsOneWidget);
      expect(find.text('With the master'), findsOneWidget);
      expect(find.text('Sent'), findsOneWidget);
      expect(find.text('Prayer request · G-2026-0423'), findsOneWidget);
      await h.tapKey(tester, 'guide-tab-answered');
      expect(
        find.text('Finding peace after my father’s passing'),
        findsOneWidget,
      );
      await h.tapKey(tester, 'guide-tab-closed');
      expect(find.text('No closed requests'), findsOneWidget);
    });
  });

  group('12.2–12.7 a new request', () {
    testWidgets('asks one thing per screen, saves the draft and sends', (
      tester,
    ) async {
      await open(tester, '/guidance/new');
      expect(find.text('1 OF 3'), findsOneWidget);
      await h.tapKey(tester, 'kind-guidance');
      await h.tapKey(tester, 'guide-continue');
      expect(find.text('What is it about?'), findsOneWidget);
      await h.tapKey(tester, 'category-2');
      await h.tapKey(tester, 'guide-continue');
      await tester.enterText(
        find.byKey(const ValueKey('guide-title')),
        'Keeping steady at work',
      );
      await tester.enterText(
        find.byKey(const ValueKey('guide-body')),
        'Dear Master, how can I carry the stillness into the day?',
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Draft saved'), findsOneWidget);
      expect(drafts.saved!.title, 'Keeping steady at work');
      expect(find.text('56 / 3,000'), findsOneWidget);
      await h.tapKey(tester, 'guide-continue');

      expect(find.text('Read it once more'), findsOneWidget);
      expect(find.text('Daily life & work'), findsOneWidget);
      await h.tapKey(tester, 'guide-send');
      final draft = guidance.sent.single;
      expect(draft.kind, GuidanceKind.guidance);
      expect(draft.categoryId, '2');
      expect(draft.body, startsWith('Dear Master'));
      expect(drafts.saved, isNull);
      expect(find.text('Your request is on its way'), findsWidgets);
      expect(find.text('G-2026-0423'), findsOneWidget);
      expect(find.textContaining('up to two weeks'), findsOneWidget);
    });

    testWidgets('a saved draft comes back', (tester) async {
      drafts.saved = const GuidanceDraft(
        kind: GuidanceKind.prayer,
        categoryId: '3',
        title: 'For my mother',
        body: 'Please hold her in prayer.',
      );
      await open(tester, '/guidance/new');
      await h.tapKey(tester, 'guide-continue');
      await h.tapKey(tester, 'guide-continue');
      expect(find.text('For my mother'), findsOneWidget);
      expect(find.text('Please hold her in prayer.'), findsOneWidget);
    });

    testWidgets('offers a consultation instead', (tester) async {
      await open(tester, '/guidance/new');
      await h.tapKey(tester, 'guide-book-instead');
      expect(find.text('STEP 1 OF 4'), findsOneWidget);
    });
  });

  group('12.9–12.11 the thread', () {
    testWidgets('waiting: steps, add something, withdraw', (tester) async {
      await open(tester, '/guidance/418');
      expect(find.text('G-2026-0418'), findsOneWidget);
      expect(find.text('Usually within two weeks'), findsOneWidget);
      expect(guidance.reads, isEmpty); // nothing to mark read yet
      await h.tapKey(tester, 'guide-add');
      await tester.enterText(
        find.byKey(const ValueKey('guide-addition')),
        'One more thing.',
      );
      await tester.pump();
      await h.tapKey(tester, 'guide-add-send');
      expect(guidance.additions.single, ('418', 'One more thing.'));
      expect(find.text('One more thing.'), findsOneWidget);
      await h.tapKey(tester, 'guide-withdraw');
      expect(find.text('Withdraw this request?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('withdraw-confirm')));
      await tester.pumpAndSettle();
      expect(guidance.withdrawn, ['418']);
      expect(find.text('Withdrawn'), findsOneWidget);
    });

    testWidgets('answered: reading marks the reply read; helpful; close', (
      tester,
    ) async {
      await open(tester, '/guidance/371');
      expect(guidance.reads, ['371']);
      expect(
        find.text(
          'The calm you find in the morning is not lost at work; it is only covered.',
        ),
        findsOneWidget,
      );
      expect(find.text('THE MASTER’S REPLY · DEC 14'), findsOneWidget);
      await h.see(tester, find.text('Three Breaths at Work'));
      await h.tapKey(tester, 'helpful-yes');
      expect(guidance.helpful.single, ('371', true));
      await h.tapKey(tester, 'guide-close');
      expect(guidance.closed.single, ('371', true));
      expect(find.text('Closed'), findsOneWidget);
      expect(find.textContaining('closed by you'), findsOneWidget);
      await h.see(
        tester,
        find.text(
          'Closed requests stay here for you to reread. Replies are never shown to anyone else.',
        ),
      );
    });

    testWidgets('the suggested teaching opens in Learn', (tester) async {
      await open(tester, '/guidance/371');
      await h.see(tester, find.text('Three Breaths at Work'));
      await tester.tap(find.text('Three Breaths at Work'));
      await tester.pumpAndSettle();
      expect(find.text('stub /lessons/three-breaths-at-work'), findsOneWidget);
    });

    testWidgets('a follow-up links back', (tester) async {
      await open(tester, '/guidance/371');
      await h.tapKey(tester, 'guide-follow-up');
      expect(find.text('Follow-up to G-2026-0371'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('guide-title')),
        'Two weeks on',
      );
      await tester.enterText(
        find.byKey(const ValueKey('guide-body')),
        'It is easier now.',
      );
      await tester.pump();
      await h.tapKey(tester, 'guide-continue');
      await h.tapKey(tester, 'guide-send');
      expect(guidance.sent.single.followUpOf, '371');
    });

    testWidgets('someone else’s thread is not available', (tester) async {
      await open(tester, '/guidance/900');
      expect(find.text('This request isn’t available.'), findsOneWidget);
      expect(find.text('Esi’s private letter'), findsNothing);
      expect(guidance.reads, isEmpty);
    });
  });

  group('layout', () {
    for (final location in [
      '/guidance',
      '/guidance/new',
      '/guidance/mine',
      '/guidance/418',
      '/guidance/371',
      '/guidance/418/sent',
    ]) {
      for (final rtl in [false, true]) {
        testWidgets(
          'no overflow at 320×568, text ×1.6${rtl ? ', RTL' : ''}: $location',
          (tester) async {
            h.phone(tester, width: 320, height: 568);
            await tester.pumpWidget(
              h.app(
                location,
                textScale: 1.6,
                direction: rtl ? TextDirection.rtl : TextDirection.ltr,
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          },
        );
      }
    }

    testWidgets('every step of a new request fits at 320×568, text ×1.6', (
      tester,
    ) async {
      h.phone(tester, width: 320, height: 568);
      await tester.pumpWidget(h.app('/guidance/new', textScale: 1.6));
      await tester.pumpAndSettle();
      await h.tapKey(tester, 'kind-prayer');
      await h.tapKey(tester, 'guide-continue');
      expect(tester.takeException(), isNull);
      await h.tapKey(tester, 'category-1');
      await h.tapKey(tester, 'guide-continue');
      await tester.enterText(
        find.byKey(const ValueKey('guide-title')),
        'For my mother',
      );
      await tester.enterText(
        find.byKey(const ValueKey('guide-body')),
        'Please hold her in prayer.',
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      await h.tapKey(tester, 'guide-continue');
      expect(find.text('Read it once more'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
