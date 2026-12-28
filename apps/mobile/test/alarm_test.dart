import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:jcf_mobile/features/alarm/alarm_controller.dart';
import 'package:jcf_mobile/features/alarm/alarm_models.dart';
import 'package:jcf_mobile/features/alarm/alarm_scheduler.dart';
import 'package:jcf_mobile/features/alarm/wake_alarm_screen.dart';
import 'package:jcf_mobile/features/music/chant_player_screen.dart';
import 'package:jcf_mobile/features/music/music_models.dart';
import 'package:jcf_mobile/features/player/media_controller.dart';
import 'package:jcf_mobile/features/player/media_models.dart';

import 'support/phase5_harness.dart';

// testNow is Friday 4 December 2026, 21:18.

void main() {
  group('next ring', () {
    test('the next chosen weekday at the time', () {
      const weekdays = WakeAlarm(hour: 5, minute: 30, days: {1, 2, 3, 4, 5});
      expect(nextRing(weekdays, testNow), DateTime(2026, 12, 7, 5, 30));
      const saturday = WakeAlarm(hour: 5, minute: 30, days: {6});
      expect(nextRing(saturday, testNow), DateTime(2026, 12, 5, 5, 30));
      const once = WakeAlarm(hour: 22, minute: 0, days: {});
      expect(nextRing(once, testNow), DateTime(2026, 12, 4, 22, 0));
      expect(nextRingOn(5, 21, 0, testNow), DateTime(2026, 12, 11, 21, 0));
    });

    test('kept as JSON', () {
      const alarm = WakeAlarm(
        hour: 6,
        minute: 15,
        days: {6, 7},
        trackId: '4',
        trackTitle: 'Awakening Chant',
        riseGently: false,
        snooze: true,
      );
      final back = WakeAlarm.fromJson(alarm.toJson());
      expect(back.days, {6, 7});
      expect(back.trackId, '4');
      expect(back.riseGently, isFalse);
      expect(back.snooze, isTrue);
    });
  });

  group('alarm controller', () {
    test('a chant that is not downloaded is refused', () async {
      final h = Phase5Harness();
      final c = await h.containerFor();
      final result = await c
          .read(alarmControllerProvider.notifier)
          .save(const WakeAlarm(trackId: '1', trackTitle: 'Awakening Chant'));
      expect(result, AlarmSaveResult.chantNotDownloaded);
      expect(h.scheduler.scheduled, isEmpty);
      expect(h.alarmStore.alarm, isNull);
    });

    test('saves, schedules, and turns off', () async {
      final h = Phase5Harness(
        records: [doneRecord(kind: 'track', id: 1, title: 'Awakening Chant')],
      );
      final c = await h.containerFor();
      final alarms = c.read(alarmControllerProvider.notifier);
      expect(
        await alarms.save(const WakeAlarm(days: {1, 3, 5}, trackId: '1')),
        AlarmSaveResult.saved,
      );
      expect(h.scheduler.permissionAsks, 1);
      expect(h.scheduler.scheduled.single.days, {1, 3, 5});
      expect(h.alarmStore.alarm?.trackId, '1');

      await alarms.turnOff();
      expect(h.scheduler.scheduled.last.enabled, isFalse);
      expect(h.alarmStore.alarm?.enabled, isFalse);
    });

    test('no notification permission, no alarm', () async {
      final h = Phase5Harness(
        records: [doneRecord(kind: 'track', id: 1, title: 'Awakening Chant')],
      );
      h.scheduler.granted = false;
      final c = await h.containerFor();
      expect(
        await c
            .read(alarmControllerProvider.notifier)
            .save(const WakeAlarm(trackId: '1')),
        AlarmSaveResult.permissionDenied,
      );
      expect(h.scheduler.scheduled, isEmpty);
    });

    test(
      'ringing plays the downloaded chant, repeating, rising gently',
      () async {
        final h = Phase5Harness(
          records: [
            doneRecord(
              kind: 'track',
              id: 1,
              title: 'Awakening Chant',
              trackKind: 'chant',
            ),
          ],
        );
        h.alarmStore.alarm = const WakeAlarm(
          trackId: '1',
          trackTitle: 'Awakening Chant',
        );
        final c = await h.containerFor();
        final alarms = c.read(alarmControllerProvider.notifier);
        expect(await alarms.handleLaunch(const AlarmLaunch()), isTrue);
        final loaded = h.engines.single.loaded!;
        expect(loaded.trackId, '1');
        expect(loaded.localPath, '$downloadsDir/track_1_standard.mp3');
        expect(c.read(mediaControllerProvider).repeatTarget, repeatForever);
        expect(h.engines.single.volumes.first, closeTo(0.05, 0.001));
        await c.read(mediaControllerProvider.notifier).close();
      },
    );

    test('Snooze on the notification rings again in 10 minutes', () async {
      final h = Phase5Harness();
      h.alarmStore.alarm = const WakeAlarm(trackId: '1', snooze: true);
      final c = await h.containerFor();
      final shown = await c
          .read(alarmControllerProvider.notifier)
          .handleLaunch(const AlarmLaunch(snooze: true));
      expect(shown, isFalse);
      expect(h.scheduler.snoozes, [const Duration(minutes: 10)]);
      expect(h.engines, isEmpty);
    });
  });

  group('5.19 Wake-up alarm screen', () {
    testWidgets('needs a downloaded chant, and offers to download it', (
      tester,
    ) async {
      phone(tester, height: 1000);
      final h = Phase5Harness();
      await tester.pumpWidget(
        h.build(WakeAlarmScreen(trackId: '1', now: testNow)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Wake-up chant'), findsOneWidget);
      expect(find.text('Awakening Chant'), findsOneWidget);
      expect(find.text('Not downloaded'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('alarm-save')));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Download the chant first, so the alarm works without internet.',
        ),
        findsOneWidget,
      );
      expect(h.scheduler.scheduled, isEmpty);

      await tester.tap(find.byKey(const ValueKey('alarm-download-chant')));
      await tester.pumpAndSettle();
      expect(h.transfers.enqueued, ['track:1']);
    });

    testWidgets('time, repeat days, rise gently; saves and schedules', (
      tester,
    ) async {
      phone(tester, height: 1000);
      final h = Phase5Harness(
        records: [
          doneRecord(
            kind: 'track',
            id: 1,
            title: 'Awakening Chant',
            trackKind: 'chant',
          ),
        ],
      );
      await tester.pumpWidget(
        h.build(WakeAlarmScreen(trackId: '1', now: testNow)),
      );
      await tester.pumpAndSettle();
      expect(find.text('5:30 AM'), findsOneWidget);
      expect(find.text('in 56 h 12 min'), findsOneWidget);
      expect(find.text('5 days a week'), findsOneWidget);
      expect(find.text('Chant'), findsOneWidget);

      // Saturday on, Monday off.
      await tester.tap(find.byKey(const ValueKey('alarm-day-6')));
      await tester.tap(find.byKey(const ValueKey('alarm-day-1')));
      await tester.pumpAndSettle();
      expect(find.text('in 8 h 12 min'), findsOneWidget);
      expect(
        tester.getSemantics(find.byKey(const ValueKey('alarm-day-6'))),
        isSemantics(isSelected: true, isButton: true),
      );

      await tester.tap(find.byKey(const ValueKey('alarm-rise')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('alarm-save')));
      await tester.pumpAndSettle();

      final saved = h.scheduler.scheduled.single;
      expect(saved.days, {2, 3, 4, 5, 6});
      expect(saved.trackId, '1');
      expect(saved.riseGently, isFalse);
      expect((saved.hour, saved.minute), (5, 30));
      expect(h.alarmStore.alarm?.days, {2, 3, 4, 5, 6});
      expect(find.text('Alarm set for 5:30 AM'), findsOneWidget);
    });

    testWidgets('choose a chant from the downloaded ones', (tester) async {
      phone(tester, height: 1000);
      final h = Phase5Harness(
        records: [
          doneRecord(
            kind: 'track',
            id: 2,
            title: 'Evening Peace Chant',
            trackKind: 'chant',
          ),
        ],
      );
      await tester.pumpWidget(h.build(WakeAlarmScreen(now: testNow)));
      await tester.pumpAndSettle();
      expect(find.text('No chant yet'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('alarm-chant')));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Only downloaded chants can wake you, so the alarm works without '
          'internet.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('alarm-chant-2')));
      await tester.pumpAndSettle();
      expect(find.text('Evening Peace Chant'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('alarm-save')));
      await tester.pumpAndSettle();
      expect(h.scheduler.scheduled.single.trackId, '2');
    });

    testWidgets('no downloaded chants: browse chants', (tester) async {
      phone(tester, height: 1000);
      final h = Phase5Harness();
      await tester.pumpWidget(h.build(WakeAlarmScreen(now: testNow)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('alarm-chant')));
      await tester.pumpAndSettle();
      expect(find.text('You have no downloaded chants yet.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('alarm-browse-chants')));
      await tester.pumpAndSettle();
      expect(find.text('route:/lessons/music'), findsOneWidget);
    });

    testWidgets('iPhone says how its alarm works (D-09, D-156)', (
      tester,
    ) async {
      phone(tester, height: 1100);
      final h = Phase5Harness();
      await tester.pumpWidget(
        h.build(WakeAlarmScreen(now: testNow), platform: TargetPlatform.iOS),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('alarm-ios-note')), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(h.build(WakeAlarmScreen(now: testNow)));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('alarm-ios-note')), findsNothing);
    });

    testWidgets('the chant player offers "Use as wake-up chant"', (
      tester,
    ) async {
      phone(tester, height: 1200);
      final h = Phase5Harness();
      await tester.pumpWidget(
        h.build(
          const ChantPlayerScreen(),
          routes: [
            GoRoute(path: '/alarm-route', builder: (_, _) => const SizedBox()),
          ],
        ),
      );
      final track = Track.fromJson(trackJson(1, 'Awakening Chant'));
      await h.container
          .read(mediaControllerProvider.notifier)
          .open(track.toPlayable());
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const ValueKey('chant-download')));
      await tester.tap(find.byKey(const ValueKey('chant-download')));
      await tester.pumpAndSettle();
      expect(h.transfers.enqueued, ['track:1']);

      await tester.ensureVisible(find.byKey(const ValueKey('chant-wake-up')));
      await tester.tap(find.byKey(const ValueKey('chant-wake-up')));
      await tester.pumpAndSettle();
      expect(find.text('route:/alarm?track=1'), findsOneWidget);
      await h.container.read(mediaControllerProvider.notifier).close();
    });

    testWidgets('no overflow at 320×568 and 1.6× text', (tester) async {
      phone(tester, width: 320, height: 568);
      final h = Phase5Harness(
        records: [doneRecord(kind: 'track', id: 1, title: 'Awakening Chant')],
      );
      await tester.pumpWidget(
        h.build(
          WakeAlarmScreen(trackId: '1', now: testNow),
          textScale: 1.6,
          platform: TargetPlatform.iOS,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
