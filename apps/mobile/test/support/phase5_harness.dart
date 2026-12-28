import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';

import 'package:jcf_mobile/features/alarm/alarm_models.dart';
import 'package:jcf_mobile/features/alarm/alarm_scheduler.dart';
import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/downloads/download_models.dart';
import 'package:jcf_mobile/features/downloads/download_platform.dart';
import 'package:jcf_mobile/features/downloads/downloads_repository.dart';
import 'package:jcf_mobile/features/lessons/learn_home_screen.dart'
    show learnProgressProvider;
import 'package:jcf_mobile/features/lessons/lessons_repository.dart';
import 'package:jcf_mobile/features/lessons/teaching_models.dart';
import 'package:jcf_mobile/features/music/music_models.dart';
import 'package:jcf_mobile/features/music/music_repository.dart';
import 'package:jcf_mobile/features/player/media_engine.dart';
import 'package:jcf_mobile/features/player/media_models.dart';
import 'package:jcf_mobile/features/wallpapers/wallpapers_repository.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

/// Fakes for Learn phase 5 (downloads, alarm, wallpapers): no platform
/// channel and no network is ever touched.

const mb = 1024 * 1024;

/// "Now" in every phase 5 test.
final testNow = DateTime(2026, 12, 4, 21, 18);

const downloadsDir = '/data/downloads';

class FakeTransfers implements FileTransfers {
  final _updates = StreamController<TransferUpdate>.broadcast();
  final enqueued = <String>[];
  final wifiOnlyFlags = <bool>[];
  final paused = <String>[];
  final resumed = <String>[];
  final cancelled = <String>[];
  final deleted = <String>[];
  bool resumeWorks = true;

  void emit(TransferUpdate update) => _updates.add(update);

  @override
  Stream<TransferUpdate> get updates => _updates.stream;

  @override
  Future<void> init() async {}

  @override
  Future<String> directory() async => downloadsDir;

  @override
  Future<bool> enqueue({
    required String id,
    required String url,
    required String filename,
    required String displayName,
    required bool wifiOnly,
  }) async {
    enqueued.add(id);
    wifiOnlyFlags.add(wifiOnly);
    return true;
  }

  @override
  Future<bool> pause(String id) async {
    paused.add(id);
    return true;
  }

  @override
  Future<bool> resume(String id) async {
    resumed.add(id);
    return resumeWorks;
  }

  @override
  Future<void> cancel(String id) async => cancelled.add(id);

  @override
  Future<void> delete(String filename) async => deleted.add(filename);
}

class FakeProbe implements ConnectivityProbe {
  NetworkKind kind = NetworkKind.wifi;

  @override
  Future<NetworkKind> current() async => kind;
}

class FakeDownloadsRepo extends DownloadsRepository {
  FakeDownloadsRepo() : super(Dio());

  DownloadAccess access = const DownloadAccess();
  final checks = <(List<int>, List<int>)>[];

  @override
  Future<DownloadAccess> check({
    List<int> teachings = const [],
    List<int> tracks = const [],
  }) async {
    checks.add((teachings, tracks));
    return access;
  }
}

class FakeScheduler implements AlarmScheduler {
  bool granted = true;
  final scheduled = <WakeAlarm>[];
  final snoozes = <Duration>[];
  int cancels = 0;
  int permissionAsks = 0;
  void Function(AlarmLaunch)? onOpen;

  @override
  Future<void> init(void Function(AlarmLaunch launch) onOpen) async =>
      this.onOpen = onOpen;

  @override
  Future<bool> requestPermission() async {
    permissionAsks++;
    return granted;
  }

  @override
  Future<void> schedule(WakeAlarm alarm, AlarmCopy copy) async =>
      scheduled.add(alarm);

  @override
  Future<void> snooze(Duration after, AlarmCopy copy) async =>
      snoozes.add(after);

  @override
  Future<void> cancelAll() async => cancels++;

  @override
  Future<AlarmLaunch?> launchDetails() async => null;
}

class MemoryAlarmStore implements AlarmStore {
  WakeAlarm? alarm;

  @override
  Future<WakeAlarm?> read() async => alarm;

  @override
  Future<void> write(WakeAlarm? alarm) async => this.alarm = alarm;
}

class FakeGallery implements WallpaperGallery {
  GallerySaveResult result = GallerySaveResult.saved;
  final saved = <(String, String)>[];
  final shared = <String>[];
  final opened = <String>[];

  @override
  Future<GallerySaveResult> saveImage(String url, String name) async {
    saved.add((url, name));
    return result;
  }

  @override
  Future<bool> shareImage(String url, String name) async {
    shared.add(url);
    return true;
  }

  @override
  Future<bool> open(String url) async {
    opened.add(url);
    return true;
  }
}

class FakeWallpapers extends WallpapersRepository {
  FakeWallpapers() : super(Dio());

  /// What `media-kit/` answers: a list, or 403 for a non-member.
  bool mediaKitDenied = false;

  @override
  Future<WallpaperPage> wallpapers() async => WallpaperPage.fromJson({
    'categories': [
      {'value': 'cosmic', 'label': 'Cosmic', 'count': 2},
      {'value': 'nature', 'label': 'Nature', 'count': 1},
    ],
    'results': [
      wallpaperJson(1, 'Cosmic', 'cosmic', tablet: true, desktop: true),
      wallpaperJson(2, 'Nebula', 'cosmic'),
      wallpaperJson(3, 'Dawn', 'nature'),
    ],
    'media_kit_allowed': !mediaKitDenied,
  });

  @override
  Future<List<MediaKitAsset>> mediaKit() async {
    if (mediaKitDenied) throw const MediaKitDenied();
    return [
      MediaKitAsset.fromJson({
        'id': 1,
        'title': 'JCF logo',
        'kind': 'logo',
        'file_url': 'https://cdn.example/logo.zip',
        'size_bytes': 2 * mb,
      }),
      MediaKitAsset.fromJson({
        'id': 2,
        'title': 'Centre banner',
        'kind': 'document',
        'file_url': 'https://cdn.example/banner.pdf',
      }),
    ];
  }
}

Map<String, dynamic> wallpaperJson(
  int id,
  String title,
  String category, {
  bool tablet = false,
  bool desktop = false,
}) => {
  'id': id,
  'title': title,
  'category': category,
  'audience': 'public',
  'thumbnail_url': '',
  'sizes': {
    'phone': {'url': 'https://cdn.example/w$id-phone.jpg', 'width': 1290},
    if (tablet) 'tablet': {'url': 'https://cdn.example/w$id-tablet.jpg'},
    if (desktop) 'desktop': {'url': 'https://cdn.example/w$id-desktop.jpg'},
  },
};

/// A track with a download offer.
Map<String, dynamic> trackJson(
  int id,
  String title, {
  String kind = 'chant',
  int size = 4 * mb,
  bool downloadable = true,
}) => {
  'id': id,
  'slug': 'track-$id',
  'title': title,
  'kind': kind,
  'credit': 'JCF Choir',
  'duration_seconds': 300,
  'file_size_bytes': size,
  'cover_url': '',
  'audio_url': 'https://cdn.example/$id.mp3',
  'language': 'english',
  'saved': false,
  'words': '',
  'meaning': '',
  'share_url': '',
  'download': {
    'allowed': downloadable,
    'expires_in_days': 28,
    'assets': downloadable
        ? [
            {
              'quality': 'standard',
              'url': 'https://cdn.example/$id.mp3',
              'size_bytes': size,
            },
          ]
        : [],
  },
};

/// A teaching detail with a download offer by quality.
Map<String, dynamic> teachingJson({
  int id = 1,
  String slug = 'teaching-1',
  String title = 'A More Conscious Tomorrow',
  String kind = 'video',
  bool downloadable = true,
  bool locked = false,
}) => {
  'id': id,
  'slug': slug,
  'topic': title,
  'author': 'Dr. Baffour Jan',
  'description': '',
  'format': 'lecture',
  'language': 'english',
  'tier': 'general',
  'media_kind': kind == 'audio' ? 'audio' : 'video',
  'lesson_type': kind,
  'kind': kind,
  'duration_seconds': 1440,
  'thumbnail_url': '',
  'topics': const [],
  'is_locked': locked,
  'locked': locked,
  'youtube_url': '',
  'media_url': 'https://cdn.example/$slug.mp4',
  'captions_url': '',
  'saved': false,
  'share_url': '',
  'chapters': const [],
  'prerequisite': null,
  'progress': null,
  'series_position': null,
  'body': '',
  'read_minutes': null,
  'translations': const [],
  'download': {
    'allowed': downloadable,
    'expires_in_days': 28,
    'assets': downloadable
        ? [
            {
              'quality': 'standard',
              'url': 'https://cdn.example/$slug.mp4',
              'size_bytes': 59 * mb,
            },
            if (kind == 'video')
              {
                'quality': 'high',
                'url': 'https://cdn.example/$slug-hd.mp4',
                'size_bytes': 120 * mb,
              },
          ]
        : [],
  },
};

class FakeLessons extends LessonsRepository {
  FakeLessons() : super(Dio());

  final details = <String, Map<String, dynamic>>{'teaching-1': teachingJson()};

  @override
  Future<TeachingDetail> detail(String slug) async =>
      TeachingDetail.fromJson(details[slug] ?? teachingJson(slug: slug));
}

class FakeMusicRepo extends MusicRepository {
  FakeMusicRepo() : super(Dio());

  final trackRows = <int, Map<String, dynamic>>{
    1: trackJson(1, 'Awakening Chant'),
    2: trackJson(2, 'Evening Peace Chant'),
  };

  @override
  Future<Track> track(String id) async => Track.fromJson(
    trackRows[int.parse(id)] ?? trackJson(int.parse(id), 'Track $id'),
  );

  @override
  Future<void> markPlayed(String id) async {}

  @override
  Future<MusicHome> home() async => const MusicHome();
}

class FakeEngine extends MediaEngine {
  PlayableItem? loaded;
  final volumes = <double>[];

  @override
  Future<void> load(PlayableItem item, {Duration? start}) async {
    loaded = item;
    value = value.copyWith(
      ready: true,
      duration: Duration(seconds: item.durationSeconds ?? 0),
    );
  }

  @override
  Future<void> play() async => value = value.copyWith(playing: true);

  @override
  Future<void> pause() async => value = value.copyWith(playing: false);

  @override
  Future<void> seek(Duration position) async =>
      value = value.copyWith(position: position);

  @override
  Future<void> setSpeed(double speed) async {}

  @override
  Future<void> setVolume(double volume) async => volumes.add(volume);
}

class _FakeAuth extends AuthController {
  _FakeAuth(this.member);
  final Member? member;

  @override
  Future<Member?> build() async => member;
}

const testMember = Member(
  id: '1',
  fullName: 'Ama Mensah',
  email: 'ama@example.com',
  phone: '',
  isMember: true,
  isStudent: false,
);

/// A finished download.
DownloadRecord doneRecord({
  required String kind,
  required int id,
  required String title,
  int size = 10 * mb,
  String mediaKind = 'video',
  String trackKind = '',
  DateTime? at,
  String? courseSlug,
  String courseTitle = '',
  int? courseLessonCount,
}) {
  final when = at ?? testNow.subtract(const Duration(days: 16));
  return DownloadRecord(
    key: '$kind:$id',
    kind: kind,
    objectId: id,
    title: title,
    url: 'https://cdn.example/$kind-$id',
    filename: '${kind}_${id}_standard.${kind == 'track' ? 'mp3' : 'mp4'}',
    mediaKind: kind == 'track' ? 'audio' : mediaKind,
    trackKind: trackKind,
    slug: '$kind-$id',
    totalBytes: size,
    receivedBytes: size,
    status: DownloadStatus.done,
    downloadedAt: when,
    checkedAt: when,
    courseSlug: courseSlug,
    courseTitle: courseTitle,
    courseLessonCount: courseLessonCount,
  );
}

/// An index as the store keeps it.
Map<String, dynamic> storeOf(
  List<DownloadRecord> records, {
  DownloadSettings settings = const DownloadSettings(),
}) => {
  'records': [for (final r in records) r.toJson()],
  'settings': settings.toJson(),
};

class Phase5Harness {
  Phase5Harness({List<DownloadRecord> records = const []})
    : store = MemoryDownloadStore(records.isEmpty ? null : storeOf(records));

  final transfers = FakeTransfers();
  final probe = FakeProbe();
  final repo = FakeDownloadsRepo();
  final scheduler = FakeScheduler();
  final alarmStore = MemoryAlarmStore();
  final gallery = FakeGallery();
  final wallpapers = FakeWallpapers();
  final lessons = FakeLessons();
  final music = FakeMusicRepo();
  final engines = <FakeEngine>[];
  final MemoryDownloadStore store;
  DateTime now = testNow;
  late ProviderContainer container;

  List<Override> overrides({Member? member = testMember}) => [
    authControllerProvider.overrideWith(() => _FakeAuth(member)),
    fileTransfersProvider.overrideWithValue(transfers),
    connectivityProbeProvider.overrideWithValue(probe),
    downloadStoreProvider.overrideWithValue(store),
    downloadsRepositoryProvider.overrideWithValue(repo),
    downloadClockProvider.overrideWithValue(() => now),
    alarmSchedulerProvider.overrideWithValue(scheduler),
    alarmStoreProvider.overrideWithValue(alarmStore),
    wallpaperGalleryProvider.overrideWithValue(gallery),
    wallpapersRepositoryProvider.overrideWithValue(wallpapers),
    lessonsRepositoryProvider.overrideWithValue(lessons),
    musicRepositoryProvider.overrideWithValue(music),
    learnProgressProvider.overrideWith((ref) async => null),
    mediaEngineFactoryProvider.overrideWithValue((kind) {
      final engine = FakeEngine();
      engines.add(engine);
      return engine;
    }),
  ];

  /// A container for unit tests, with the member signed in (or not).
  Future<ProviderContainer> containerFor({Member? member = testMember}) async {
    container = ProviderContainer(overrides: overrides(member: member));
    addTearDown(container.dispose);
    await container.read(authControllerProvider.future);
    return container;
  }

  Widget build(
    Widget screen, {
    Member? member = testMember,
    double textScale = 1,
    TargetPlatform? platform,
    List<RouteBase> routes = const [],
  }) {
    final router = GoRouter(
      initialLocation: '/start',
      routes: [
        GoRoute(path: '/start', builder: (_, _) => screen),
        ...routes,
        for (final path in [
          '/login',
          '/lessons',
          '/lessons/music',
          '/lessons/downloads',
          '/lessons/downloads/manage',
          '/lessons/series/:slug',
          '/lessons/wallpapers',
          '/lessons/:slug',
          '/alarm',
          '/player/chant',
          '/player/audio',
          '/player/video',
          '/settings',
          '/activities',
          '/appointments',
          '/consultations',
          '/guidance',
          '/give',
        ])
          GoRoute(
            path: path,
            builder: (_, state) => Scaffold(body: Text('route:${state.uri}')),
          ),
      ],
    );
    return ProviderScope(
      overrides: overrides(member: member),
      child: Consumer(
        builder: (context, ref, _) {
          container = ProviderScope.containerOf(context);
          return MaterialApp.router(
            routerConfig: router,
            theme: ThemeData(platform: platform),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
          );
        },
      ),
    );
  }
}

void phone(WidgetTester tester, {double width = 390, double height = 900}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}
