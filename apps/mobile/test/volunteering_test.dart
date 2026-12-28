import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jcf_mobile/features/events/event_reminders.dart';
import 'package:jcf_mobile/features/volunteer/volunteer_api.dart';
import 'package:jcf_mobile/features/volunteer/volunteer_models.dart';
import 'package:jcf_mobile/features/volunteer/volunteer_reminders.dart';

import 'support/community_fakes.dart';

/// Volunteering (design 16): roles, shifts with capacity and approval,
/// sign-up, reminders and calendar, cancelling, hours and totals.
void main() {
  setUp(() {
    resetCommunity();
    volRepo.put(farm());
    volRepo.put(
      farm(
        id: 4,
        title: 'Children’s programme helper',
        needsApproval: true,
        shifts: [shift(id: 41, start: DateTime(2026, 12, 12, 9))],
      ),
    );
  });

  HoursYear year() => HoursYear(
    year: 2026,
    years: const [2026, 2025],
    entries: [
      HoursEntry(
        id: '1',
        title: 'Sunday welcome team',
        date: DateTime(2026, 11, 29),
        hours: 2.5,
        area: 'Accra Centre',
      ),
      HoursEntry(
        id: '2',
        title: 'Farm day · Aburi',
        date: DateTime(2026, 11, 21),
        hours: 5,
        source: HoursSource.shift,
        status: HoursStatus.confirmed,
        area: 'Farm · Aburi',
      ),
      HoursEntry(
        id: '3',
        title: 'Farm day · Aburi',
        date: DateTime(2026, 11, 7),
        hours: 5,
        source: HoursSource.shift,
        status: HoursStatus.confirmed,
        area: 'Farm · Aburi',
      ),
      HoursEntry(
        id: '4',
        title: 'Live stream camera crew',
        date: DateTime(2026, 10, 4),
        hours: 1,
        status: HoursStatus.confirmed,
        area: 'Live stream crew',
      ),
    ],
  );

  group('models', () {
    test('totals count confirmed hours only, by month and place', () {
      final y = year();
      expect(y.total, 11);
      expect(y.waitingTotal, 2.5);
      expect(y.days, 3);
      expect(y.places, 2);
      expect(y.months.map((m) => (m.month.month, m.total)), [
        (11, 10.0),
        (10, 1.0),
      ]);
      expect(y.areas.first, ('Farm · Aburi', 10.0));
    });

    test('parses a sign-up', () {
      final s = volSignupFromJiva({
        'id': '019b-9',
        'status': 'PENDING',
        'shift': {
          'id': '019b-s1',
          'starts_at': '2026-12-05T07:00:00Z',
          'ends_at': '2026-12-05T12:00:00Z',
          'places_left': 3,
        },
        'opportunity': {
          'id': '019b-o3',
          'title': 'Farm',
          'category': 'FARM',
          'bring': ['Hat', ''],
        },
        'can_cancel': true,
        'hours': '5.0',
      });
      expect(s.status, SignupStatus.pending);
      expect(
        (s.id, s.shift.id, s.opportunity.id),
        ('019b-9', '019b-s1', '019b-o3'),
      );
      expect(s.opportunity.category, VolCategory.farm);
      expect(s.opportunity.bring, ['Hat']);
      expect(s.hours, 5.0);
      expect(s.shift.placesLeft, 3);
    });

    test('reminders: own key range, confirmed and ahead only', () {
      expect(volunteerReminderKey('5'), 'volunteer:5');
      final s = VolSignup(
        id: '1',
        status: SignupStatus.confirmed,
        shift: shift(id: 1, start: DateTime(2026, 12, 5, 7)),
        opportunity: farm(),
      );
      expect(wantsReminder(s, communityNow), isTrue);
      expect(
        wantsReminder(s.copyWith(status: SignupStatus.pending), communityNow),
        isFalse,
      );
      expect(wantsReminder(s, DateTime(2026, 12, 6)), isFalse);
    });
  });

  group('guests (D-55)', () {
    for (final path in [
      '/volunteer',
      '/volunteer/opportunities',
      '/volunteer/opportunities/3',
      '/volunteer/opportunities/3/signup',
      '/volunteer/shifts',
      '/volunteer/shifts/500',
      '/volunteer/hours',
      '/volunteer/hours/log',
      '/volunteer/summary',
    ]) {
      testWidgets('are asked to sign in: $path', (tester) async {
        await openAt(tester, path, loggedIn: false);
        expect(find.text('Sign in to volunteer'), findsOneWidget);
      });
    }
  });

  group('16.1 home · 16.2 list · 16.3 detail', () {
    testWidgets('home shows this year, needs help soon and the shortcuts', (
      tester,
    ) async {
      volRepo.hoursYear = year();
      await openAt(tester, '/volunteer');
      expect(find.text('Volunteering'), findsOneWidget);
      expect(find.text('11 hours'), findsOneWidget);
      expect(find.text('None yet'), findsOneWidget);
      expect(find.text('Farm days at Aburi'), findsOneWidget);
      expect(find.text('6 needed'), findsOneWidget);
      expect(find.text('Check needed'), findsOneWidget);
      await tapIt(tester, 'vol-log-hours');
      expect(find.text('What did you do?'), findsOneWidget);
    });

    testWidgets('list filters by category', (tester) async {
      await openAt(tester, '/volunteer/opportunities');
      expect(find.text('Farm days at Aburi'), findsOneWidget);
      await tapIt(tester, 'cat-online');
      expect(find.text('No roles here yet.'), findsOneWidget);
    });

    testWidgets('detail lists the facts and the coordinator', (tester) async {
      await openAt(tester, '/volunteer/opportunities/4');
      expect(find.text('Children’s programme helper'), findsOneWidget);
      expect(
        find.text('For ages 14 and up, no experience needed'),
        findsOneWidget,
      );
      expect(
        find.text(
          'A coordinator confirms each sign-up for this role before it counts.',
        ),
        findsOneWidget,
      );
      expect(find.text('Sister Esi Boateng'), findsOneWidget);
    });
  });

  group('16.4 sign-up · 16.5 confirmation', () {
    testWidgets('full days cannot be chosen; two days sign up with transport', (
      tester,
    ) async {
      await openAt(tester, '/volunteer/opportunities/3');
      await tapIt(tester, 'vol-choose');
      expect(find.text('Which days can you come?'), findsOneWidget);
      expect(find.text('Full'), findsOneWidget);
      expect(find.text('Choose your days'), findsOneWidget);
      // The full day does nothing.
      await tapIt(tester, 'shift-33');
      expect(find.text('Choose your days'), findsOneWidget);
      await tapIt(tester, 'shift-31');
      await tapIt(tester, 'shift-32');
      expect(find.text('Sign up for 2 days'), findsOneWidget);
      expect(find.text('Bus leaves East Legon at 6:00 AM'), findsOneWidget);
      await tapIt(tester, 'vol-transport');
      await tapIt(tester, 'vol-signup');
      expect(volRepo.signUps.single.$2, unorderedEquals(['31', '32']));
      expect(volRepo.signUps.single.$3, isTrue);
      // 16.5
      expect(find.text('Thank you, Ama'), findsOneWidget);
      expect(
        find.text(
          'You’re down for 2 days. Sister Esi Boateng will see you there.',
        ),
        findsOneWidget,
      );
      expect(find.text('We’ll remind you the day before.'), findsOneWidget);
      // A reminder a day before each confirmed shift, in the events' range.
      expect(device.notifications.scheduled.length, 2);
      for (final id in device.notifications.scheduled.keys) {
        expect(id, inInclusiveRange(eventReminderIdBase, eventReminderIdLast));
      }
      expect(
        device.notifications.scheduled.values,
        contains(DateTime(2026, 12, 4, 7)),
      );
      expect(
        device.notifications.payloads.values,
        everyElement(startsWith('event:/volunteer/shifts/')),
      );
      await tapIt(tester, 'vol-thanks-calendar');
      expect(device.calendar.added.length, 2);
      expect(device.calendar.added.first.allDay, isFalse);
      await tapIt(tester, 'vol-thanks-done');
      expect(find.text('My activities'), findsOneWidget);
    });

    testWidgets('a role needing approval waits, and sets no reminder', (
      tester,
    ) async {
      await openAt(tester, '/volunteer/opportunities/4/signup');
      await tapIt(tester, 'shift-41');
      await tapIt(tester, 'vol-signup');
      expect(
        find.textContaining('The coordinator will confirm your day soon'),
        findsOneWidget,
      );
      expect(find.text('Waiting for the coordinator'), findsOneWidget);
      expect(device.notifications.scheduled, isEmpty);
    });

    testWidgets('a day that filled meanwhile is explained', (tester) async {
      await openAt(tester, '/volunteer/opportunities/3/signup');
      await tapIt(tester, 'shift-32');
      volRepo.put(
        farm(
          shifts: [
            shift(
              id: 32,
              start: DateTime(2026, 12, 12, 7),
              capacity: 4,
              taken: 4,
            ),
          ],
        ),
      );
      await tapIt(tester, 'vol-signup');
      expect(
        find.text('One of those days has just filled up. Please choose again.'),
        findsOneWidget,
      );
    });

    testWidgets('a deep link to the thank-you page shows my shifts', (
      tester,
    ) async {
      await openAt(tester, '/volunteer/opportunities/3/thanks');
      expect(find.text('My activities'), findsOneWidget);
    });
  });

  group('16.6 my activities · 16.7 task detail', () {
    Future<String> signedUp() async {
      final s = await volRepo.signUp('3', ['31']);
      return s.single.id;
    }

    testWidgets('lists coming up and done', (tester) async {
      await signedUp();
      await openAt(tester, '/volunteer/shifts');
      expect(find.text('Coming up (1)'), findsOneWidget);
      expect(find.text('Farm days at Aburi'), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('No past shifts yet.'), findsOneWidget);
    });

    testWidgets('detail shows bring, meeting point, call; cancel frees it', (
      tester,
    ) async {
      final id = await signedUp();
      await openAt(tester, '/volunteer/shifts/$id');
      expect(find.text('Confirmed'), findsOneWidget);
      expect(find.text('Hat'), findsOneWidget);
      expect(find.text('Planting the new tomato beds.'), findsOneWidget);
      await tapIt(tester, 'vol-shift-calendar');
      expect(device.calendar.added.single.title, 'Farm days at Aburi');
      // The reminder exists, then cancelling removes it.
      await tester.pumpWidget(communityApp('/volunteer/shifts'));
      await tester.pumpAndSettle();
      expect(device.notifications.scheduled.length, 1);
      await tester.pumpWidget(communityApp('/volunteer/shifts/$id'));
      await tester.pumpAndSettle();
      await tapIt(tester, 'vol-cant-come');
      expect(find.text('Can’t come?'), findsOneWidget);
      await tapIt(tester, 'vol-cancel-confirm');
      expect(volRepo.cancelled, [id]);
      expect(
        find.text('Done. Your place is free for someone else.'),
        findsOneWidget,
      );
      expect(device.notifications.scheduled, isEmpty);
      expect(find.byKey(const ValueKey('vol-cant-come')), findsNothing);
    });

    testWidgets('a missing shift says so', (tester) async {
      await openAt(tester, '/volunteer/shifts/999');
      expect(find.text('This is no longer available.'), findsOneWidget);
    });
  });

  group('16.8 log · 16.9 history · 16.10 summary', () {
    testWidgets('logs hours in half-hour steps for confirmation', (
      tester,
    ) async {
      await openAt(tester, '/volunteer/hours/log');
      await tapIt(tester, 'hours-send');
      expect(find.text('Say what you did.'), findsOneWidget);
      expect(volRepo.logged, isEmpty);
      await tester.enterText(
        find.byKey(const ValueKey('hours-title')).first,
        'Sunday welcome team',
      );
      await tapIt(tester, 'hours-more');
      await tapIt(tester, 'hours-more');
      await tapIt(tester, 'hours-more');
      expect(find.text('2.5 h'), findsOneWidget);
      await tapIt(tester, 'hours-less');
      expect(find.text('2 h'), findsOneWidget);
      await tapIt(tester, 'hours-send');
      expect(volRepo.logged.single.$1, 'Sunday welcome team');
      expect(volRepo.logged.single.$2, DateTime(2026, 12, 3));
      expect(volRepo.logged.single.$3, 2.0);
    });

    testWidgets('history: waiting apart, months with totals', (tester) async {
      volRepo.hoursYear = year();
      await openAt(tester, '/volunteer/hours');
      expect(find.text('11 hours'), findsOneWidget);
      expect(find.text('WAITING FOR CONFIRMATION'), findsOneWidget);
      expect(find.text('NOVEMBER'), findsOneWidget);
      expect(find.text('10 h'), findsOneWidget);
      expect(find.text('2026'), findsWidgets);
      expect(find.text('2025'), findsOneWidget);
      await seeIt(
        tester,
        find.text(
          'Hours waiting for confirmation aren’t counted in totals yet.',
        ),
      );
    });

    testWidgets('summary is a thank-you with places', (tester) async {
      volRepo.hoursYear = year();
      await openAt(tester, '/volunteer/summary?year=2026');
      expect(find.text('YOUR SERVICE IN 2026'), findsOneWidget);
      expect(find.text('11 hours'), findsOneWidget);
      expect(find.text('across 3 days, at 2 places'), findsOneWidget);
      expect(find.text('Farm · Aburi'), findsOneWidget);
      expect(find.text('The JCF volunteer team'), findsOneWidget);
    });
  });

  group('layout', () {
    for (final location in [
      '/volunteer',
      '/volunteer/opportunities',
      '/volunteer/opportunities/3',
      '/volunteer/opportunities/3/signup',
      '/volunteer/shifts',
      '/volunteer/hours',
      '/volunteer/hours/log',
      '/volunteer/summary',
    ]) {
      for (final rtl in [false, true]) {
        testWidgets(
          'no overflow at 320×568, text ×1.6${rtl ? ', RTL' : ''}: $location',
          (tester) async {
            volRepo.hoursYear = year();
            phoneSize(tester, width: 320, height: 568);
            await tester.pumpWidget(
              communityApp(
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

    testWidgets('shift detail and thank-you fit at 320×568, text ×1.6', (
      tester,
    ) async {
      final s = await volRepo.signUp('3', ['31']);
      phoneSize(tester, width: 320, height: 568);
      await tester.pumpWidget(
        communityApp('/volunteer/shifts/${s.single.id}', textScale: 1.6),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(
        communityApp('/volunteer/opportunities/3/signup', textScale: 1.6),
      );
      await tester.pumpAndSettle();
      await tapIt(tester, 'shift-32');
      await tapIt(tester, 'vol-signup');
      expect(find.text('Thank you, Ama'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
