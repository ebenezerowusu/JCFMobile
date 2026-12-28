import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jcf_mobile/features/consultations/consultation_api.dart';
import 'package:jcf_mobile/features/consultations/consultation_models.dart';
import 'package:jcf_mobile/features/consultations/consultation_reminders.dart';
import 'package:jcf_mobile/features/events/event_reminders.dart';

import 'support/consult_fakes.dart';
import 'support/consult_harness.dart';
import 'support/events_fakes.dart';

void main() {
  setUp(() {
    repo = FakeConsultationsRepository();
    guidance = FakeGuidanceRepository();
    drafts = MemoryGuidanceDraftStore();
    device = EventDevice(now: now);
    final confirmed = consultation();
    repo.upcoming = [confirmed];
    repo.details['41'] = confirmed;
  });

  group('rules', () {
    test('reads a JIVA consultation with a proposal and history', () {
      final c = consultationFromJiva({
        'id': '019b4e2a-6c1d-7a43-9f0e-2d5b8c7a1e31',
        'mode': 'REMOTE',
        'status': 'PROPOSED',
        'date': '2026-12-17',
        'starts_at': '2026-12-17T14:00:00Z',
        'confirmed': false,
        'proposal': {
          'starts_at': '2026-12-17T15:30:00Z',
          'note': 'The consultant has a programme until 3 PM.',
          'answer_by': '2026-12-15T00:00:00Z',
        },
        'topic': 'PRACTICE',
        'can_change': true,
        'join': {'allowed': false, 'reason': 'not_confirmed'},
        'history': [
          {
            'kind': 'REQUESTED',
            'actor': 'MEMBER',
            'at': '2026-12-03T09:12:00Z',
          },
        ],
      });
      expect(c.id, '019b4e2a-6c1d-7a43-9f0e-2d5b8c7a1e31');
      expect(c.remote, isTrue);
      expect(c.state, ConsultationState.answerNeeded);
      expect(c.topic, 'practice');
      expect(
        c.proposal!.startsAt,
        DateTime.utc(2026, 12, 17, 15, 30).toLocal(),
      );
      expect(c.history.single.kind, 'requested');
      expect(c.history.single.actor, 'member');
      expect(c.join!.reason, 'not_confirmed');
      expect(
        consultationFromJiva({'status': 'SCHEDULED'}).status,
        ConsultationStatus.confirmed,
      );
      expect(
        consultationFromJiva({'status': 'DONE'}).status,
        ConsultationStatus.completed,
      );
    });

    test('reads JIVA options: weekdays from 1 Monday to 0 Monday', () {
      final o = consultationOptionsFromJiva({
        'remote_available': true,
        'remote_weekdays': [1, 7],
        'centres': [
          {
            'id': 'c-1',
            'name': 'Accra',
            'city': 'Accra',
            'weekdays': [6],
          },
        ],
        'preferred_centre_id': 'c-1',
      });
      expect(o.remoteWeekdays, [0, 6]);
      expect(o.centres.single.weekdays, [5]);
      expect(o.centres.single.area, 'Accra');
      expect(o.preferredCentreId, 'c-1');
    });

    test('one plain status per consultation', () {
      expect(
        consultation(status: ConsultationStatus.requested).state,
        ConsultationState.waiting,
      );
      expect(consultation().state, ConsultationState.confirmed);
      expect(
        consultation(pendingStart: DateTime(2026, 12, 19, 9, 30)).state,
        ConsultationState.changeRequested,
      );
      expect(
        consultation(status: ConsultationStatus.cancelled).state,
        ConsultationState.cancelled,
      );
    });

    test('moving or cancelling stops 24 hours before (D-23)', () {
      final c = consultation(startsAt: DateTime(2026, 12, 15, 10, 30));
      expect(c.canChangeAt(DateTime(2026, 12, 14, 10, 30)), isTrue);
      expect(c.canChangeAt(DateTime(2026, 12, 14, 10, 31)), isFalse);
      // The server's word wins.
      expect(consultation(canChange: false).canChangeAt(now), isFalse);
      // An office suggestion can always be answered with another time.
      final proposed = consultation(
        status: ConsultationStatus.proposed,
        startsAt: DateTime(2026, 12, 3, 12),
        proposal: ConsultationProposal(startsAt: DateTime(2026, 12, 4, 15)),
      );
      expect(proposed.canChangeAt(now), isTrue);
      expect(
        consultation(status: ConsultationStatus.completed).canChangeAt(now),
        isFalse,
      );
    });

    test('reminder keys never meet an activity id', () {
      expect(consultationReminderKey('41'), 'consultation:41');
      expect(
        consultationReminderKey('41'),
        isNot(consultationReminderKey('42')),
      );
    });
  });

  group('guests', () {
    for (final path in [
      '/consultations',
      '/consultations/book',
      '/consultations/mine',
      '/consultations/41',
    ]) {
      testWidgets('are asked to sign in: $path', (tester) async {
        await open(tester, path, loggedIn: false);
        expect(find.text('Sign in to book a consultation'), findsOneWidget);
        expect(repo.booked, isEmpty);
        await tester.tap(find.text('Sign In'));
        await tester.pumpAndSettle();
        expect(find.text('stub /login'), findsOneWidget);
      });
    }
  });

  group('11.1 home and 11.2 information', () {
    testWidgets('shows the next consultation and the entry points', (
      tester,
    ) async {
      await open(tester, '/consultations');
      expect(find.text('YOUR NEXT CONSULTATION'), findsOneWidget);
      expect(find.text('Confirmed'), findsOneWidget);
      expect(find.text('Book a consultation'), findsOneWidget);
      expect(find.text('My consultations'), findsOneWidget);
      await tester.tap(find.text('How consultations work'));
      await tester.pumpAndSettle();
      expect(find.text('30 minutes'), findsOneWidget);
      expect(find.textContaining('within 2 working days'), findsOneWidget);
      expect(find.textContaining('up to 24 hours before'), findsOneWidget);
    });
  });

  group('11.3–11.8 booking', () {
    testWidgets('books onsite at the preferred centre, end to end', (
      tester,
    ) async {
      await open(tester, '/consultations/book');
      expect(find.text('STEP 1 OF 4'), findsOneWidget);
      await tapKey(tester, 'mode-onsite');
      expect(find.text('Accra Centre'), findsOneWidget);
      await tapKey(tester, 'consult-continue');

      expect(find.text('STEP 2 OF 4'), findsOneWidget);
      expect(find.text('December 2026'), findsOneWidget);
      // A full day and a closed day cannot be picked.
      await tester.tap(find.byKey(const ValueKey('day-24')));
      await tester.tap(find.byKey(const ValueKey('day-14')));
      await tester.pumpAndSettle();
      expect(find.text('Continue'), findsOneWidget);
      expect(find.bySemanticsLabel('December 24, full'), findsOneWidget);
      await tapKey(tester, 'day-15');
      expect(find.text('Continue · Tue, Dec 15'), findsOneWidget);
      await tapKey(tester, 'consult-continue');

      expect(find.text('STEP 3 OF 4'), findsOneWidget);
      // Taken times stay on screen, crossed out and not pickable.
      expect(
        find.bySemanticsLabel(RegExp(r'^10:00\sAM, taken$')),
        findsOneWidget,
      );
      await tapKey(tester, 'slot-10-0');
      expect(find.text('Continue'), findsOneWidget);
      await tapKey(tester, 'slot-10-30');
      await tapKey(tester, 'consult-continue');

      expect(find.text('STEP 4 OF 4'), findsOneWidget);
      await see(tester, find.text('+233 24 ••• 5678'));
      await tapKey(tester, 'topic-practice');
      await tester.enterText(
        find.byKey(const ValueKey('consult-note')),
        'Going deeper.',
      );
      await tapKey(tester, 'first-yes');
      await tapKey(tester, 'consult-continue');

      expect(find.text('Check your request'), findsOneWidget);
      expect(find.text('Onsite · Accra Centre, East Legon'), findsOneWidget);
      expect(find.text('My practice · first consultation'), findsOneWidget);
      expect(find.text('Going deeper.'), findsOneWidget);
      await tapKey(tester, 'consult-send');

      final draft = repo.booked.single;
      expect(draft.mode, ConsultationMode.onsite);
      expect(draft.centre!.id, '1');
      expect(draft.slot, DateTime(2026, 12, 15, 10, 30));
      expect(draft.topic, 'practice');
      expect(draft.firstTime, isTrue);
      expect(find.text('Request sent'), findsWidgets);
      expect(find.text('Waiting for confirmation'), findsOneWidget);
      expect(
        find.text('You can add it to your calendar once it’s confirmed.'),
        findsOneWidget,
      );
    });

    testWidgets(
      'a time taken meanwhile sends the member back to pick another',
      (tester) async {
        repo.refuseBook = 'slot_taken';
        await open(tester, '/consultations/book');
        await tapKey(tester, 'mode-remote');
        await tapKey(tester, 'consult-continue');
        await tapKey(tester, 'day-17');
        await tapKey(tester, 'consult-continue');
        await tapKey(tester, 'slot-14-0');
        await tapKey(tester, 'consult-continue');
        await tapKey(tester, 'topic-path');
        await tapKey(tester, 'consult-continue');
        await tapKey(tester, 'consult-send');
        expect(repo.booked.single.mode, ConsultationMode.remote);
        expect(repo.booked.single.centre, isNull);
        expect(
          find.text('That time was just taken. Please pick another.'),
          findsOneWidget,
        );
        expect(find.text('STEP 3 OF 4'), findsOneWidget);
      },
    );

    testWidgets('a follow-up keeps type and centre and starts at the day', (
      tester,
    ) async {
      repo.past = [
        consultation(
          id: '30',
          status: ConsultationStatus.completed,
          startsAt: DateTime(2026, 10, 20, 11),
          upcoming: false,
        ),
      ];
      await open(tester, '/consultations/mine?tab=past');
      expect(find.text('Want to continue the conversation?'), findsOneWidget);
      await tapKey(tester, 'consult-follow-up');
      expect(find.text('STEP 2 OF 4'), findsOneWidget);
    });
  });

  group('11.9–11.12 tracking', () {
    testWidgets('lists upcoming with plain statuses and past apart', (
      tester,
    ) async {
      repo.upcoming = [
        consultation(),
        consultation(
          id: '42',
          mode: ConsultationMode.remote,
          status: ConsultationStatus.proposed,
          startsAt: DateTime(2026, 12, 17, 14),
          proposal: ConsultationProposal(
            startsAt: DateTime(2026, 12, 17, 15, 30),
          ),
        ),
      ];
      repo.past = [
        consultation(
          id: '31',
          status: ConsultationStatus.cancelled,
          cancelledBy: 'member',
          startsAt: DateTime(2026, 9, 8, 9, 30),
          upcoming: false,
        ),
      ];
      await open(tester, '/consultations/mine');
      expect(find.text('Confirmed'), findsOneWidget);
      expect(find.text('In 12 days'), findsOneWidget);
      expect(find.text('Your answer needed'), findsOneWidget);
      expect(find.text('New time suggested'), findsOneWidget);
      await tester.tap(find.text('Past'));
      await tester.pumpAndSettle();
      expect(find.text('Cancelled by you'), findsOneWidget);
    });

    testWidgets('a confirmed consultation: place, calendar and reminders', (
      tester,
    ) async {
      await open(tester, '/consultations/41');
      expect(find.text('Tuesday, December 15'), findsOneWidget);
      expect(find.text('Accra Centre'), findsOneWidget);
      expect(find.textContaining('Ask at the front desk'), findsOneWidget);
      // Reminders: a day before and 15 minutes before, inside 7400–7799,
      // saying when and where — never the topic.
      final scheduled = device.notifications.scheduled;
      expect(scheduled.values.toSet(), {
        DateTime(2026, 12, 14, 10, 30),
        DateTime(2026, 12, 15, 10, 15),
      });
      for (final id in scheduled.keys) {
        expect(id, inInclusiveRange(eventReminderIdBase, eventReminderIdLast));
        expect(device.notifications.payloads[id], 'event:/consultations/41');
        expect(device.notifications.bodies[id], isNot(contains('practice')));
      }
      expect(device.permissions.requests, 0);
      final saved = device.store.saved.single;
      expect(saved.title, 'Consultation · Accra Centre');
      expect(saved.eventId, consultationReminderKey('41'));

      await tapKey(tester, 'consult-calendar');
      final entry = device.calendar.added.single;
      expect(entry.title, 'JCF consultation');
      expect(entry.start, DateTime(2026, 12, 15, 10, 30));
      expect(entry.end, DateTime(2026, 12, 15, 11));
      expect(entry.notes, isEmpty);

      await see(tester, find.text('Directions'));
      await tester.tap(find.text('Directions'));
      await tester.pumpAndSettle();
      expect(device.directions.calls.single.$1, 5.63);
    });

    testWidgets('a cancelled consultation clears its reminders', (
      tester,
    ) async {
      await open(tester, '/consultations/41');
      expect(device.notifications.scheduled, hasLength(2));
      await tapKey(tester, 'consult-cancel');
      expect(find.text('Cancel this consultation?'), findsWidgets);
      await tapKey(tester, 'reason-cant_make');
      await tapKey(tester, 'cancel-confirm');
      expect(repo.cancelled.single, ('41', 'cant_make'));
      expect(device.notifications.scheduled, isEmpty);
      expect(device.store.saved, isEmpty);
    });

    testWidgets('the office’s new time must be accepted (11.12)', (
      tester,
    ) async {
      repo.details['42'] = consultation(
        id: '42',
        mode: ConsultationMode.remote,
        status: ConsultationStatus.proposed,
        startsAt: DateTime(2026, 12, 17, 14),
        proposal: ConsultationProposal(
          startsAt: DateTime(2026, 12, 17, 15, 30),
          note: 'The consultant has a programme until 3 PM that day.',
          answerBy: DateTime(2026, 12, 15),
        ),
      );
      await open(tester, '/consultations/42');
      expect(find.text('The office suggested a new time'), findsOneWidget);
      expect(
        find.text('“The consultant has a programme until 3 PM that day.”'),
        findsOneWidget,
      );
      expect(
        find.textContaining('If you don’t answer by Tue, Dec 15'),
        findsOneWidget,
      );
      expect(find.text('New time suggested'), findsOneWidget);
      expect(find.text('After you accept'), findsOneWidget);
      // No reminder for a time not yet agreed.
      expect(device.notifications.scheduled, isEmpty);
      await tapKey(tester, 'consult-accept');
      expect(repo.accepted, ['42']);
      expect(find.text('New time accepted.'), findsOneWidget);
      expect(
        device.notifications.scheduled.values,
        contains(DateTime(2026, 12, 17, 15, 15)),
      );
    });

    testWidgets('inside 24 hours there is no move or cancel, only a call', (
      tester,
    ) async {
      repo.details['41'] = consultation(
        startsAt: DateTime(2026, 12, 3, 20),
        canChange: false,
      );
      await open(tester, '/consultations/41');
      expect(find.byKey(const ValueKey('consult-reschedule')), findsNothing);
      expect(find.byKey(const ValueKey('consult-cancel')), findsNothing);
      await see(tester, find.byKey(const ValueKey('consult-call')));
      expect(
        find.text(
          'It’s too late to change this in the app. Please call the centre.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('consult-call')));
      await tester.pumpAndSettle();
      expect(device.links.opened.last, 'tel:+233302000000');
    });

    testWidgets('a waiting request explains the office confirms it', (
      tester,
    ) async {
      repo.details['41'] = consultation(status: ConsultationStatus.requested);
      await open(tester, '/consultations/41');
      expect(find.text('Waiting for confirmation'), findsOneWidget);
      expect(find.text('After the office confirms'), findsOneWidget);
      expect(find.byKey(const ValueKey('consult-calendar')), findsNothing);
    });
  });

  group('11.13 reschedule', () {
    testWidgets('asks for a new time and keeps the current one', (
      tester,
    ) async {
      await open(tester, '/consultations/41/reschedule');
      expect(find.text('NOW'), findsOneWidget);
      expect(
        find.text(
          'Your current time is kept until the office confirms the new one.',
        ),
        findsOneWidget,
      );
      await tapKey(tester, 'rday-12-19');
      await tapKey(tester, 'slot-9-30');
      expect(
        find.textContaining(RegExp(r'Ask for Sat, Dec 19 · 9:30\sAM')),
        findsOneWidget,
      );
      await tapKey(tester, 'reschedule-send');
      expect(repo.rescheduled.single, ('41', DateTime(2026, 12, 19, 9, 30)));
      // Reminders stay on the confirmed time.
      expect(
        device.notifications.scheduled.values,
        contains(DateTime(2026, 12, 14, 10, 30)),
      );
    });

    testWidgets('is refused inside the 24 hours', (tester) async {
      repo.details['41'] = consultation(startsAt: DateTime(2026, 12, 3, 20));
      await open(tester, '/consultations/41/reschedule');
      expect(
        find.text(
          'It’s too late to change this in the app. Please call the centre.',
        ),
        findsOneWidget,
      );
    });
  });

  group('11.15 join', () {
    testWidgets('the link opens only inside its window', (tester) async {
      final start = now.add(const Duration(minutes: 10));
      repo.details['43'] = consultation(
        id: '43',
        mode: ConsultationMode.remote,
        startsAt: start,
      );
      await open(tester, '/consultations/43/join');
      expect(find.text('Your consultation starts in'), findsOneWidget);
      expect(find.text('10:00'), findsOneWidget);
      await tapKey(tester, 'join-open');
      expect(repo.joins, ['43']);
      expect(
        device.links.opened.single,
        'https://meet.google.com/abc-defg-hij',
      );
    });

    testWidgets('too early: disabled and explained', (tester) async {
      repo.details['43'] = consultation(
        id: '43',
        mode: ConsultationMode.remote,
        startsAt: now.add(const Duration(hours: 3)),
      );
      await open(tester, '/consultations/43/join');
      expect(
        find.text('The link opens 15 minutes before the start.'),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('join-open')),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      expect(repo.joins, isEmpty);
    });
  });

  group('layout', () {
    for (final location in [
      '/consultations',
      '/consultations/info',
      '/consultations/book',
      '/consultations/mine',
      '/consultations/41',
      '/consultations/42',
      '/consultations/41/sent',
      '/consultations/41/reschedule',
      '/consultations/41/cancel',
      '/consultations/43/join',
    ]) {
      for (final rtl in [false, true]) {
        testWidgets(
          'no overflow at 320×568, text ×1.6${rtl ? ', RTL' : ''}: $location',
          (tester) async {
            phone(tester, width: 320, height: 568);
            repo.details['42'] = consultation(
              id: '42',
              status: ConsultationStatus.proposed,
              proposal: ConsultationProposal(
                startsAt: DateTime(2026, 12, 17, 15, 30),
                note: 'The consultant has a programme until 3 PM that day.',
                answerBy: DateTime(2026, 12, 15),
              ),
            );
            repo.details['43'] = consultation(
              id: '43',
              mode: ConsultationMode.remote,
              startsAt: now.add(const Duration(minutes: 10)),
            );
            await tester.pumpWidget(
              app(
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

    testWidgets('every booking step fits at 320×568, text ×1.6', (
      tester,
    ) async {
      phone(tester, width: 320, height: 568);
      await tester.pumpWidget(app('/consultations/book', textScale: 1.6));
      await tester.pumpAndSettle();
      await tapKey(tester, 'mode-onsite');
      await tapKey(tester, 'consult-continue');
      expect(tester.takeException(), isNull);
      await tapKey(tester, 'day-15');
      await tapKey(tester, 'consult-continue');
      expect(tester.takeException(), isNull);
      await tapKey(tester, 'slot-10-30');
      await tapKey(tester, 'consult-continue');
      expect(tester.takeException(), isNull);
      await tapKey(tester, 'topic-health');
      await tapKey(tester, 'consult-continue');
      expect(find.text('Check your request'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
