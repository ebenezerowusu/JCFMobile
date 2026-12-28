import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jcf_mobile/features/downloads/download_controller.dart';
import 'package:jcf_mobile/features/downloads/download_manager_screen.dart';
import 'package:jcf_mobile/features/downloads/download_models.dart';
import 'package:jcf_mobile/features/downloads/download_platform.dart';
import 'package:jcf_mobile/features/downloads/downloads_repository.dart';
import 'package:jcf_mobile/features/downloads/downloads_screen.dart';
import 'package:jcf_mobile/features/lessons/course_models.dart';
import 'package:jcf_mobile/features/lessons/lesson_detail_screen.dart';
import 'package:jcf_mobile/features/lessons/teaching_models.dart';
import 'package:jcf_mobile/features/more/quick_actions_screen.dart';
import 'package:jcf_mobile/features/music/music_models.dart';
import 'package:jcf_mobile/features/player/media_controller.dart';

import 'support/phase5_harness.dart';

TeachingDetail _teaching([Map<String, dynamic>? json]) =>
    TeachingDetail.fromJson(json ?? teachingJson());

Track _track(int id, {int size = 4 * mb}) =>
    Track.fromJson(trackJson(id, 'Chant $id', size: size));

Map<String, dynamic> _lesson(int id, {String status = 'not_started'}) => {
  'lesson_id': id,
  'slug': 'lesson-$id',
  'title': 'Lesson $id',
  'type': 'video',
  'kind': 'video',
  'duration_seconds': 600,
  'progress_percentage': 0,
  'status': status,
  'index': id,
  'is_next': false,
  'locked_reason': status == 'locked' ? 'tier' : '',
  'path_name': '',
  'prerequisite': {'required': false, 'satisfied': true},
  'access': {'allowed': status != 'locked'},
  'destination': {'type': 'video', 'lesson_id': id, 'slug': 'lesson-$id'},
};

SeriesDetail _course() => SeriesDetail.fromJson({
  'id': 7,
  'slug': 'awareness-foundations',
  'title': 'Awareness Foundations',
  'modules': [
    {
      'id': 1,
      'index': 1,
      'title': 'Arriving',
      'lessons': [_lesson(11), _lesson(12, status: 'locked'), _lesson(13)],
    },
  ],
  'download_total_bytes': 118 * mb,
  'downloadable_count': 2,
});

void main() {
  group('download controller', () {
    test(
      'queues a teaching at the chosen quality, then plays it offline',
      () async {
        final h = Phase5Harness();
        final c = await h.containerFor();
        final downloads = c.read(downloadControllerProvider.notifier);
        await downloads.ensureLoaded();
        await downloads.setQuality(DownloadQuality.high);

        final outcome = await downloads.downloadTeaching(_teaching());
        expect(outcome, DownloadOutcome.queued);
        expect(h.transfers.enqueued, ['teaching:1']);
        expect(h.transfers.wifiOnlyFlags, [true]);
        var record = c.read(downloadControllerProvider).records['teaching:1']!;
        expect(record.quality, DownloadQuality.high);
        expect(record.filename, 'teaching_1_high.mp4');
        expect(record.totalBytes, 120 * mb);
        expect(downloads.localPathFor('teaching:1'), isNull);

        h.transfers.emit(const TransferUpdate('teaching:1', progress: 0.5));
        await Future<void>.delayed(Duration.zero);
        record = c.read(downloadControllerProvider).records['teaching:1']!;
        expect(record.status, DownloadStatus.running);
        expect(record.receivedBytes, 60 * mb);

        h.transfers.emit(
          const TransferUpdate('teaching:1', status: TransferStatus.complete),
        );
        await Future<void>.delayed(Duration.zero);
        record = c.read(downloadControllerProvider).records['teaching:1']!;
        expect(record.isDone, isTrue);
        expect(record.downloadedAt, testNow);
        expect(
          downloads.localPathFor('teaching:1'),
          '$downloadsDir/teaching_1_high.mp4',
        );
        // The index is kept between launches.
        expect((h.store.data!['records'] as List).single['status'], 'done');
        // Asking again is "already".
        expect(
          await downloads.downloadTeaching(_teaching()),
          DownloadOutcome.already,
        );
      },
    );

    test('Wi-Fi only blocks mobile data; offline is refused', () async {
      final h = Phase5Harness();
      final c = await h.containerFor();
      final downloads = c.read(downloadControllerProvider.notifier);
      h.probe.kind = NetworkKind.cellular;
      expect(
        await downloads.downloadTrack(_track(1)),
        DownloadOutcome.wifiRequired,
      );
      expect(h.transfers.enqueued, isEmpty);

      h.probe.kind = NetworkKind.none;
      expect(await downloads.downloadTrack(_track(1)), DownloadOutcome.offline);

      await downloads.setWifiOnly(false);
      h.probe.kind = NetworkKind.cellular;
      expect(await downloads.downloadTrack(_track(1)), DownloadOutcome.queued);
      expect(h.transfers.wifiOnlyFlags, [false]);
    });

    test('a guest is asked to sign in (D-124)', () async {
      final h = Phase5Harness();
      final c = await h.containerFor(member: null);
      final downloads = c.read(downloadControllerProvider.notifier);
      expect(
        await downloads.downloadTrack(_track(1)),
        DownloadOutcome.signInRequired,
      );
      expect(
        await downloads.downloadTeaching(_teaching()),
        DownloadOutcome.signInRequired,
      );
      expect(h.transfers.enqueued, isEmpty);
    });

    test('nothing the server will not allow is queued', () async {
      final h = Phase5Harness();
      final c = await h.containerFor();
      final downloads = c.read(downloadControllerProvider.notifier);
      expect(
        await downloads.downloadTeaching(
          _teaching(teachingJson(downloadable: false)),
        ),
        DownloadOutcome.unavailable,
      );
      expect(
        await downloads.downloadTeaching(_teaching(teachingJson(locked: true))),
        DownloadOutcome.unavailable,
      );
    });

    test('the storage cap is enforced, counting the queue', () async {
      final h = Phase5Harness(
        records: [
          doneRecord(kind: 'teaching', id: 5, title: 'Big', size: 80 * mb),
        ],
      );
      final c = await h.containerFor();
      final downloads = c.read(downloadControllerProvider.notifier);
      await downloads.ensureLoaded();
      await downloads.setCap(100 * mb);
      expect(
        await downloads.downloadTrack(_track(1, size: 30 * mb)),
        DownloadOutcome.overCap,
      );
      expect(
        await downloads.downloadTrack(_track(2, size: 15 * mb)),
        DownloadOutcome.queued,
      );
      // 80 + 15 queued: another 10 does not fit.
      expect(
        await downloads.downloadTrack(_track(3, size: 10 * mb)),
        DownloadOutcome.overCap,
      );
    });

    test('expired downloads are re-checked: kept ones renew, lost ones go, '
        'kinds the server did not check stay as they are', () async {
      final old = testNow.subtract(const Duration(days: 30));
      final h = Phase5Harness(
        records: [
          doneRecord(kind: 'teaching', id: 1, title: 'Gone', at: old),
          doneRecord(kind: 'teaching', id: 4, title: 'Kept', at: old),
          doneRecord(kind: 'track', id: 2, title: 'Unchecked', at: old),
          doneRecord(kind: 'track', id: 3, title: 'Fresh'),
        ],
      );
      h.repo.access = const DownloadAccess(
        teachings: {'4'},
        checked: {'teachings'},
      );
      final c = await h.containerFor();
      final downloads = c.read(downloadControllerProvider.notifier);
      await downloads.ensureLoaded();
      // Expired files do not play until checked.
      expect(downloads.localPathFor('teaching:4'), isNull);
      await downloads.refreshExpired();

      expect(h.repo.checks, hasLength(1));
      expect(h.repo.checks.single, unorderedEquals([1, 4]));
      final state = c.read(downloadControllerProvider);
      expect(
        state.records.keys,
        unorderedEquals(['teaching:4', 'track:2', 'track:3']),
      );
      expect(h.transfers.deleted, ['teaching_1_standard.mp4']);
      expect(state.records['teaching:4']!.checkedAt, testNow);
      expect(state.records['teaching:4']!.daysLeft(testNow), 28);
      expect(downloads.localPathFor('teaching:4'), isNotNull);
      // Tracks are not answered by the JIVA API yet (D-371).
      expect(state.records['track:2']!.checkedAt, old);
      expect(downloads.localPathFor('track:2'), isNull);
    });

    test('offline, an expired download stays but does not play', () async {
      final old = testNow.subtract(const Duration(days: 29));
      final h = Phase5Harness(
        records: [doneRecord(kind: 'track', id: 2, title: 'Kept', at: old)],
      );
      final c = await h.containerFor(member: null);
      final downloads = c.read(downloadControllerProvider.notifier);
      await downloads.ensureLoaded();
      await downloads.refreshExpired();
      expect(h.repo.checks, isEmpty);
      expect(c.read(downloadControllerProvider).records, hasLength(1));
      expect(downloads.localPathFor('track:2'), isNull);
    });

    test('the player prefers the downloaded file', () async {
      final h = Phase5Harness(
        records: [doneRecord(kind: 'track', id: 1, title: 'Awakening Chant')],
      );
      final c = await h.containerFor();
      await c.read(downloadControllerProvider.notifier).ensureLoaded();
      await c
          .read(mediaControllerProvider.notifier)
          .open(_track(1).toPlayable());
      expect(
        h.engines.single.loaded!.localPath,
        '$downloadsDir/track_1_standard.mp3',
      );
      expect(h.engines.single.loaded!.isOffline, isTrue);

      // Something not downloaded streams.
      await c
          .read(mediaControllerProvider.notifier)
          .open(_track(2).toPlayable());
      expect(h.engines.last.loaded!.localPath, isNull);
      expect(h.engines.last.loaded!.mediaUrl, 'https://cdn.example/2.mp3');
    });

    test('pause, resume, a lost transfer restarts, cancel and retry', () async {
      final h = Phase5Harness();
      final c = await h.containerFor();
      final downloads = c.read(downloadControllerProvider.notifier);
      await downloads.downloadTrack(_track(1));
      await downloads.downloadTrack(_track(2));

      await downloads.pause('track:1');
      expect(h.transfers.paused, ['track:1']);
      expect(
        c.read(downloadControllerProvider).records['track:1']!.status,
        DownloadStatus.paused,
      );
      await downloads.resume('track:1');
      expect(h.transfers.resumed, ['track:1']);
      expect(
        c.read(downloadControllerProvider).records['track:1']!.status,
        DownloadStatus.running,
      );

      // The transfer failed; retrying when it cannot resume starts it again.
      h.transfers.emit(
        const TransferUpdate('track:2', status: TransferStatus.failed),
      );
      await Future<void>.delayed(Duration.zero);
      expect(
        c.read(downloadControllerProvider).records['track:2']!.status,
        DownloadStatus.failed,
      );
      h.transfers.resumeWorks = false;
      await downloads.retry('track:2');
      expect(h.transfers.enqueued, ['track:1', 'track:2', 'track:2']);

      await downloads.cancel('track:1');
      expect(h.transfers.cancelled, ['track:1']);
      expect(h.transfers.deleted, ['track_1_standard.mp3']);
      expect(c.read(downloadControllerProvider).records.keys, ['track:2']);
    });

    test('a course downloads its open lessons that have files', () async {
      final h = Phase5Harness();
      h.lessons.details['lesson-11'] = teachingJson(id: 11, slug: 'lesson-11');
      h.lessons.details['lesson-13'] = teachingJson(
        id: 13,
        slug: 'lesson-13',
        downloadable: false,
      );
      final c = await h.containerFor();
      final outcome = await c
          .read(downloadControllerProvider.notifier)
          .downloadCourse(_course());
      expect(outcome, DownloadOutcome.queued);
      // Lesson 12 is locked; lesson 13 has no download offer.
      expect(h.transfers.enqueued, ['teaching:11']);
      final record = c.read(downloadControllerProvider).records['teaching:11']!;
      expect(record.courseSlug, 'awareness-foundations');
      expect(record.courseTitle, 'Awareness Foundations');
      expect(record.courseLessonCount, 3);
      expect(record.group, DownloadGroup.courses);
    });
  });

  group('5.20 Downloads', () {
    List<DownloadRecord> library() => [
      doneRecord(
        kind: 'teaching',
        id: 1,
        title: 'A More Conscious Tomorrow',
        size: 59 * mb,
      ),
      doneRecord(
        kind: 'teaching',
        id: 2,
        title: 'Listening Without Judgement',
        mediaKind: 'audio',
        size: 18 * mb,
      ),
      doneRecord(
        kind: 'teaching',
        id: 11,
        title: 'Noticing the Noise',
        size: 50 * mb,
        courseSlug: 'awareness-foundations',
        courseTitle: 'Awareness Foundations',
        courseLessonCount: 10,
      ),
      doneRecord(
        kind: 'track',
        id: 4,
        title: 'Evening Peace Chant',
        trackKind: 'chant',
        size: 4 * mb,
      ),
    ];

    testWidgets('grouped with sizes, expiry and the storage bar', (
      tester,
    ) async {
      phone(tester, height: 1400);
      final h = Phase5Harness(records: library());
      await tester.pumpWidget(h.build(const DownloadsScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Downloads'), findsOneWidget);
      expect(
        find.text('4 items ready without internet · 131 MB'),
        findsOneWidget,
      );
      expect(find.text('131 MB of 2 GB limit'), findsOneWidget);
      expect(find.text('TEACHINGS'), findsOneWidget);
      expect(find.text('2 · 77 MB'), findsOneWidget);
      expect(find.text('COURSES'), findsOneWidget);
      expect(find.text('MUSIC'), findsOneWidget);
      expect(find.text('Video · 59 MB · Expires in 12 days'), findsOneWidget);
      expect(find.text('Audio · 18 MB · Expires in 12 days'), findsOneWidget);
      expect(
        find.text('1 of 10 lessons · 50 MB · Expires in 12 days'),
        findsOneWidget,
      );
      expect(find.text('Chant · 4 MB'), findsOneWidget);
    });

    testWidgets('remove one with the bin, another by swiping', (tester) async {
      phone(tester, height: 1400);
      final h = Phase5Harness(records: library());
      await tester.pumpWidget(h.build(const DownloadsScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('download-remove-track:4')));
      await tester.pumpAndSettle();
      expect(find.text('Evening Peace Chant'), findsNothing);
      expect(find.text('Download removed'), findsOneWidget);
      expect(h.transfers.deleted, ['track_4_standard.mp3']);

      await tester.drag(
        find.byKey(const ValueKey('download-teaching:2')),
        const Offset(-600, 0),
      );
      await tester.pumpAndSettle();
      expect(find.text('Listening Without Judgement'), findsNothing);
      expect(h.transfers.deleted, contains('teaching_2_standard.mp4'));
      expect(
        h.container.read(downloadControllerProvider).records.keys,
        unorderedEquals(['teaching:1', 'teaching:11']),
      );
    });

    testWidgets('a row plays its file', (tester) async {
      phone(tester, height: 1400);
      final h = Phase5Harness(records: library());
      await tester.pumpWidget(h.build(const DownloadsScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Listening Without Judgement'));
      await tester.pumpAndSettle();
      expect(find.text('route:/player/audio'), findsOneWidget);
      expect(
        h.engines.single.loaded!.localPath,
        '$downloadsDir/teaching_2_standard.mp4',
      );
    });

    testWidgets('empty state', (tester) async {
      phone(tester);
      final h = Phase5Harness();
      await tester.pumpWidget(h.build(const DownloadsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Nothing downloaded yet'), findsOneWidget);
      expect(find.text('Browse teachings'), findsOneWidget);
    });

    testWidgets('a guest is asked to sign in (D-124)', (tester) async {
      phone(tester);
      final h = Phase5Harness();
      await tester.pumpWidget(h.build(const DownloadsScreen(), member: null));
      await tester.pumpAndSettle();
      expect(find.text('Sign in to download'), findsOneWidget);
      expect(find.byKey(const ValueKey('downloads-manage')), findsNothing);
    });
  });

  group('5.21 Download manager', () {
    DownloadRecord active(int id, DownloadStatus status, int received) =>
        DownloadRecord(
          key: 'teaching:$id',
          kind: 'teaching',
          objectId: id,
          title: 'Lesson $id',
          url: 'https://cdn.example/$id.mp4',
          filename: 'teaching_${id}_standard.mp4',
          totalBytes: 59 * mb,
          receivedBytes: received,
          status: status,
        );

    testWidgets('queue: progress, pause, resume, retry and cancel', (
      tester,
    ) async {
      phone(tester, height: 1400);
      final h = Phase5Harness(
        records: [
          active(1, DownloadStatus.running, 38 * mb),
          active(2, DownloadStatus.failed, 18 * mb),
          active(3, DownloadStatus.paused, 10 * mb),
        ],
      );
      await tester.pumpWidget(h.build(const DownloadManagerScreen()));
      await tester.pumpAndSettle();

      expect(find.text('IN PROGRESS · 3'), findsOneWidget);
      expect(find.text('38 MB of 59 MB'), findsOneWidget);
      expect(find.text('Failed — connection lost'), findsOneWidget);
      expect(find.text('Paused · 10 MB of 59 MB'), findsOneWidget);
      // The progress is announced.
      expect(find.bySemanticsLabel('Lesson 1, 64% downloaded'), findsOneWidget);

      await tester.tap(find.byTooltip('Pause download of Lesson 1'));
      await tester.pumpAndSettle();
      expect(h.transfers.paused, ['teaching:1']);
      expect(find.byTooltip('Resume download of Lesson 1'), findsOneWidget);

      await tester.tap(find.byTooltip('Resume download of Lesson 3'));
      await tester.pumpAndSettle();
      expect(h.transfers.resumed, ['teaching:3']);

      await tester.tap(find.byTooltip('Retry Lesson 2'));
      await tester.pumpAndSettle();
      expect(h.transfers.resumed, ['teaching:3', 'teaching:2']);

      await tester.tap(find.byTooltip('Cancel download of Lesson 2'));
      await tester.pumpAndSettle();
      expect(h.transfers.cancelled, ['teaching:2']);
      expect(find.text('Lesson 2'), findsNothing);
    });

    testWidgets('Wi-Fi only blocks resuming on mobile data', (tester) async {
      phone(tester, height: 1400);
      final h = Phase5Harness(records: [active(3, DownloadStatus.paused, 0)]);
      h.probe.kind = NetworkKind.cellular;
      await tester.pumpWidget(h.build(const DownloadManagerScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Resume download of Lesson 3'));
      await tester.pumpAndSettle();
      expect(h.transfers.resumed, isEmpty);
      expect(
        find.text('Connect to Wi-Fi, or turn off Wi-Fi only.'),
        findsOneWidget,
      );
    });

    testWidgets('settings: Wi-Fi only, quality, limit and remove all', (
      tester,
    ) async {
      phone(tester, height: 1400);
      final h = Phase5Harness(
        records: [doneRecord(kind: 'track', id: 4, title: 'Chant')],
      );
      await tester.pumpWidget(h.build(const DownloadManagerScreen()));
      await tester.pumpAndSettle();
      DownloadSettings settings() =>
          h.container.read(downloadControllerProvider).settings;

      expect(find.text('Download on Wi-Fi only'), findsOneWidget);
      expect(settings().wifiOnly, isTrue);
      await tester.tap(find.byKey(const ValueKey('setting-wifi')));
      await tester.pumpAndSettle();
      expect(settings().wifiOnly, isFalse);

      expect(find.text('Standard (saves data)'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('setting-quality')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('quality-high')));
      await tester.pumpAndSettle();
      expect(settings().quality, DownloadQuality.high);
      expect(find.text('High'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('setting-cap')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey('cap-${5 * 1024 * mb}')));
      await tester.pumpAndSettle();
      expect(settings().capBytes, 5 * 1024 * mb);
      expect(find.text('5 GB'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('setting-remove-all')));
      await tester.pumpAndSettle();
      expect(find.text('Remove all downloads?'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('downloads-remove-all-confirm')),
      );
      await tester.pumpAndSettle();
      expect(h.transfers.deleted, ['track_4_standard.mp3']);
      expect(h.container.read(downloadControllerProvider).records, isEmpty);
      expect(find.text('All downloads removed'), findsOneWidget);
      // Settings were saved with the index.
      expect((h.store.data!['settings'] as Map)['quality'], 'high');
    });
  });

  group('buttons that were "coming soon"', () {
    testWidgets('teaching Download queues for a signed-in reader', (
      tester,
    ) async {
      phone(tester, height: 1400);
      final h = Phase5Harness();
      await tester.pumpWidget(
        h.build(const LessonDetailScreen(slug: 'teaching-1')),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('teaching-download')),
      );
      await tester.tap(find.byKey(const ValueKey('teaching-download')));
      await tester.pumpAndSettle();
      expect(h.transfers.enqueued, ['teaching:1']);
      expect(find.text('Downloading…'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);

      h.transfers.emit(
        const TransferUpdate('teaching:1', status: TransferStatus.complete),
      );
      await tester.pumpAndSettle();
      expect(find.text('Downloaded'), findsOneWidget);
    });

    testWidgets('the More tab opens Downloads, the alarm and wallpapers', (
      tester,
    ) async {
      phone(tester, height: 1600);
      final h = Phase5Harness();
      await tester.pumpWidget(h.build(const QuickActionsScreen()));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Downloads'));
      await tester.tap(find.text('Downloads'));
      await tester.pumpAndSettle();
      expect(find.text('route:/lessons/downloads'), findsOneWidget);
    });
  });

  group('small screen at 1.6× text', () {
    Future<void> check(
      WidgetTester tester,
      Widget screen,
      Phase5Harness h,
    ) async {
      phone(tester, width: 320, height: 568);
      await tester.pumpWidget(h.build(screen, textScale: 1.6));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    testWidgets('downloads', (tester) async {
      await check(
        tester,
        const DownloadsScreen(),
        Phase5Harness(
          records: [
            doneRecord(
              kind: 'teaching',
              id: 1,
              title: 'A More Conscious Tomorrow',
            ),
            doneRecord(
              kind: 'track',
              id: 4,
              title: 'Evening Peace Chant',
              trackKind: 'chant',
            ),
          ],
        ),
      );
    });

    testWidgets('download manager', (tester) async {
      await check(
        tester,
        const DownloadManagerScreen(),
        Phase5Harness(
          records: [
            DownloadRecord(
              key: 'teaching:1',
              kind: 'teaching',
              objectId: 1,
              title: 'A More Conscious Tomorrow, the long title',
              url: 'https://cdn.example/1.mp4',
              filename: 'teaching_1_standard.mp4',
              totalBytes: 59 * mb,
              receivedBytes: 38 * mb,
              status: DownloadStatus.running,
            ),
          ],
        ),
      );
    });
  });
}
