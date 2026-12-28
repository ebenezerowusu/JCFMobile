import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';

import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/lessons/learn_home_screen.dart';
import 'package:jcf_mobile/features/music/chant_player_screen.dart';
import 'package:jcf_mobile/features/music/music_library_view.dart';
import 'package:jcf_mobile/features/music/music_models.dart';
import 'package:jcf_mobile/features/music/music_repository.dart';
import 'package:jcf_mobile/features/music/playlist_screens.dart';
import 'package:jcf_mobile/features/player/media_controller.dart';
import 'package:jcf_mobile/features/player/media_engine.dart';
import 'package:jcf_mobile/features/player/media_models.dart';
import 'package:jcf_mobile/features/saved/saved_repository.dart';
import 'package:jcf_mobile/features/saved/saved_screen.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

// ---------------------------------------------------------------------------
// fakes: no platform channel and no network is ever touched
// ---------------------------------------------------------------------------

class FakeEngine extends MediaEngine {
  PlayableItem? loaded;

  @override
  Future<void> load(PlayableItem item, {Duration? start}) async {
    loaded = item;
    value = value.copyWith(
      ready: true,
      duration: Duration(seconds: item.durationSeconds ?? 0),
      position: start ?? Duration.zero,
    );
  }

  @override
  Future<void> play() async =>
      value = value.copyWith(playing: true, completed: false);

  @override
  Future<void> pause() async => value = value.copyWith(playing: false);

  @override
  Future<void> seek(Duration position) async =>
      value = value.copyWith(position: position);

  @override
  Future<void> setSpeed(double speed) async {}

  void finish() => value = value.copyWith(
    position: value.duration,
    playing: false,
    completed: true,
  );
}

Map<String, dynamic> trackJson(
  int id,
  String title, {
  String kind = 'chant',
  int seconds = 260,
  int? size = 5000000,
  String words = 'Peace within, peace around',
  String meaning = 'May I be calm, and the world with me.',
}) => {
  'id': id,
  'slug': 'track-$id',
  'title': title,
  'kind': kind,
  'credit': 'JCF Choir',
  'duration_seconds': seconds,
  'file_size_bytes': size,
  'cover_url': '',
  'audio_url': 'https://cdn.example/$id.mp3',
  'language': 'english',
  'saved': false,
  'words': words,
  'meaning': meaning,
  'share_url': 'https://jcf.example/music/track-$id',
};

final _tracks = {
  'chant': [
    trackJson(1, 'Evening Peace Chant'),
    trackJson(2, 'Awakening Chant', seconds: 365),
  ],
  'song': [trackJson(3, 'Gratitude Song', kind: 'song', seconds: 228)],
  'instrumental': <Map<String, dynamic>>[],
  'sleep': <Map<String, dynamic>>[],
};

Map<String, dynamic> playlistJson(
  int id,
  String title, {
  bool mine = false,
  bool featured = false,
  List<Map<String, dynamic>>? items,
}) {
  final rows =
      items ??
      [
        {'id': 11, 'kind': 'track', 'track': trackJson(1, 'Evening Peace')},
        {
          'id': 12,
          'kind': 'track',
          'track': trackJson(2, 'Awakening Chant', seconds: 365),
        },
        {'id': 13, 'kind': 'track', 'track': trackJson(4, 'Breath of Light')},
      ];
  var seconds = 0;
  var size = 0;
  for (final r in rows) {
    final track = r['track'] as Map<String, dynamic>?;
    seconds += (track?['duration_seconds'] as int?) ?? 0;
    size += (track?['file_size_bytes'] as int?) ?? 0;
  }
  return {
    'id': id,
    'title': title,
    'cover_url': '',
    'is_curated': !mine,
    'is_mine': mine,
    'is_featured': featured,
    'saved': false,
    'item_count': rows.length,
    'track_count': rows.where((r) => r['kind'] == 'track').length,
    'teaching_count': rows.where((r) => r['kind'] == 'teaching').length,
    'total_duration_seconds': seconds,
    'total_size_bytes': size == 0 ? null : size,
    'items': rows,
  };
}

class FakeMusic extends MusicRepository {
  FakeMusic() : super(Dio());

  final played = <String>[];
  final created = <String>[];
  final renamed = <(String, String)>[];
  final deleted = <String>[];
  final added = <(String, String, String)>[];
  final removed = <(String, String)>[];
  final reorders = <(String, List<String>)>[];
  final savedCalls = <(String, String, bool)>[];
  final queries = <TrackQuery>[];

  late final Map<int, Map<String, dynamic>> playlists = {
    5: playlistJson(5, 'Morning Chants', featured: true),
    6: playlistJson(
      6,
      'Deep Rest',
      items: [
        {
          'id': 21,
          'kind': 'track',
          'track': trackJson(3, 'Gratitude Song', kind: 'song'),
        },
      ],
    ),
    9: playlistJson(9, 'Before sleep', mine: true),
  };

  @override
  Future<MusicHome> home() async => MusicHome.fromJson({
    'featured': playlists[5],
    'kinds': [
      {'value': 'chant', 'count': 2},
      {'value': 'song', 'count': 1},
    ],
    'recent': const [],
  });

  @override
  Future<List<Track>> tracks(TrackQuery query) async {
    queries.add(query);
    final rows = query.kind.isEmpty
        ? _tracks.values.expand((r) => r)
        : _tracks[query.kind] ?? const [];
    return [
      for (final r in rows)
        if (query.search.isEmpty ||
            (r['title'] as String).toLowerCase().contains(
              query.search.toLowerCase(),
            ))
          Track.fromJson(r),
    ];
  }

  @override
  Future<Track> track(String id) async {
    for (final r in _tracks.values.expand((r) => r)) {
      if ('${r['id']}' == id) return Track.fromJson(r);
    }
    return Track.fromJson(trackJson(int.parse(id), 'Track $id'));
  }

  @override
  Future<void> markPlayed(String id) async => played.add(id);

  @override
  Future<bool> setTrackSaved(String id, {required bool saved}) async {
    savedCalls.add(('track', id, saved));
    return saved;
  }

  @override
  Future<bool> setPlaylistSaved(String id, {required bool saved}) async {
    savedCalls.add(('playlist', id, saved));
    return saved;
  }

  @override
  Future<List<Playlist>> curated() async => [
    for (final p in playlists.values)
      if (p['is_curated'] == true) Playlist.fromJson(p),
  ];

  @override
  Future<List<Playlist>> mine() async => [
    for (final p in playlists.values)
      if (p['is_mine'] == true) Playlist.fromJson(p),
  ];

  @override
  Future<Playlist> playlist(String id) async =>
      Playlist.fromJson(playlists[int.parse(id)]!);

  @override
  Future<Playlist> create(String title) async {
    created.add(title);
    final json = playlistJson(40, title, mine: true, items: const []);
    playlists[40] = json;
    return Playlist.fromJson(json);
  }

  @override
  Future<Playlist> rename(String id, String title) async {
    renamed.add((id, title));
    final key = int.parse(id);
    playlists[key] = {...playlists[key]!, 'title': title};
    return Playlist.fromJson(playlists[key]!);
  }

  @override
  Future<void> delete(String id) async {
    deleted.add(id);
    playlists.remove(int.parse(id));
  }

  @override
  Future<bool> addItem(
    String playlistId, {
    required String kind,
    required String objectId,
  }) async {
    added.add((playlistId, kind, objectId));
    return true;
  }

  @override
  Future<Playlist> removeItem(String playlistId, String itemId) async {
    removed.add((playlistId, itemId));
    final key = int.parse(playlistId);
    final json = playlists[key]!;
    final items = [
      for (final i in json['items'] as List)
        if ('${(i as Map)['id']}' != itemId) i as Map<String, dynamic>,
    ];
    playlists[key] = playlistJson(
      key,
      json['title'] as String,
      mine: true,
      items: items,
    );
    return Playlist.fromJson(playlists[key]!);
  }

  @override
  Future<Playlist> reorder(String playlistId, List<String> itemIds) async {
    reorders.add((playlistId, itemIds));
    final key = int.parse(playlistId);
    final json = playlists[key]!;
    final byId = {
      for (final i in json['items'] as List)
        '${(i as Map)['id']}': i as Map<String, dynamic>,
    };
    playlists[key] = playlistJson(
      key,
      json['title'] as String,
      mine: true,
      items: [for (final id in itemIds) byId[id]!],
    );
    return Playlist.fromJson(playlists[key]!);
  }
}

class FakeSaved extends SavedRepository {
  FakeSaved() : super(Dio());

  final calls = <(String, String, bool)>[];

  @override
  Future<SavedPage> list() async => SavedPage.fromJson({
    'counts': {'teaching': 1, 'track': 1, 'inspiration': 1},
    'results': [
      {
        'kind': 'inspiration',
        'object_id': 7,
        'saved_at': DateTime.now().toIso8601String(),
        'title': 'Freedom begins within',
        'image_url': '',
        'inspiration': {'id': 7, 'slug': 'freedom', 'reading_time_minutes': 3},
      },
      {
        'kind': 'teaching',
        'object_id': 8,
        'saved_at': DateTime.now()
            .subtract(const Duration(days: 1))
            .toIso8601String(),
        'title': 'A More Conscious Tomorrow',
        'duration_seconds': 1440,
        'teaching': {
          'id': 8,
          'slug': 'conscious-tomorrow',
          'topic': 'A More Conscious Tomorrow',
          'format': 'lecture',
          'language': 'english',
          'tier': 'general',
          'media_kind': 'video',
          'kind': 'video',
          'is_locked': false,
          'duration_seconds': 1440,
        },
      },
      {
        'kind': 'track',
        'object_id': 2,
        'saved_at': DateTime.now()
            .subtract(const Duration(days: 2))
            .toIso8601String(),
        'title': 'Awakening Chant',
        'duration_seconds': 365,
        'track': trackJson(2, 'Awakening Chant', seconds: 365),
      },
    ],
  });

  @override
  Future<bool> setSaved(
    String kind,
    String objectId, {
    required bool saved,
  }) async {
    calls.add((kind, objectId, saved));
    return saved;
  }
}

class _FakeAuth extends AuthController {
  _FakeAuth(this.member);
  final Member? member;

  @override
  Future<Member?> build() async => member;
}

const _member = Member(
  id: '1',
  fullName: 'Ama Mensah',
  email: 'ama@example.com',
  phone: '',
  isMember: true,
  isStudent: false,
);

class Harness {
  final engines = <FakeEngine>[];
  final music = FakeMusic();
  final saved = FakeSaved();
  late ProviderContainer container;

  FakeEngine get engine => engines.last;
  MediaSessionState get state => container.read(mediaControllerProvider);

  Widget build(
    Widget screen, {
    Member? member = _member,
    double textScale = 1,
    int seed = 7,
  }) {
    final router = GoRouter(
      initialLocation: '/start',
      routes: [
        GoRoute(path: '/start', builder: (_, _) => screen),
        GoRoute(
          path: '/player/chant',
          builder: (_, _) => const ChantPlayerScreen(),
        ),
        GoRoute(
          path: '/lessons/playlists',
          builder: (_, _) => const PlaylistsScreen(),
        ),
        GoRoute(
          path: '/lessons/playlists/:id',
          builder: (_, state) =>
              PlaylistDetailScreen(id: state.pathParameters['id']!),
        ),
        for (final path in [
          '/login',
          '/lessons',
          '/lessons/:slug',
          '/inspirations/:id',
          '/activities/:id',
          '/live/:id',
        ])
          GoRoute(
            path: path,
            builder: (_, state) => Scaffold(body: Text('route:${state.uri}')),
          ),
      ],
    );
    return ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(() => _FakeAuth(member)),
        mediaEngineFactoryProvider.overrideWithValue((kind) {
          final engine = FakeEngine();
          engines.add(engine);
          return engine;
        }),
        musicRepositoryProvider.overrideWithValue(music),
        savedRepositoryProvider.overrideWithValue(saved),
        shuffleRandomProvider.overrideWithValue(Random(seed)),
        learnProgressProvider.overrideWith((ref) async => null),
      ],
      child: Consumer(
        builder: (context, ref, _) {
          container = ProviderScope.containerOf(context);
          return MaterialApp.router(
            routerConfig: router,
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

/// The library as a page, so the tests do not need the Learn shell.
const _library = Scaffold(body: MusicLibraryView());

void main() {
  group('5.15 Music & chants library', () {
    testWidgets('featured playlist, kind chips and track rows', (tester) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(h.build(_library));
      await tester.pumpAndSettle();

      expect(find.text('PLAYLIST OF THE WEEK'), findsOneWidget);
      expect(find.text('Morning Chants'), findsOneWidget);
      // Three chants, 4:20 + 6:05 + 4:20 = 14:45, rounded up.
      expect(find.text('3 chants · 15 min'), findsOneWidget);
      for (final label in ['Chants', 'Songs', 'Instrumental', 'Sleep']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('Evening Peace Chant'), findsOneWidget);
      expect(find.text('JCF Choir · 4:20'), findsOneWidget);
      expect(find.text('Gratitude Song'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('music-kind-song')));
      await tester.pumpAndSettle();
      expect(find.text('Gratitude Song'), findsOneWidget);
      expect(find.text('Evening Peace Chant'), findsNothing);
      expect(h.music.queries.last.kind, 'song');

      await tester.ensureVisible(
        find.byKey(const ValueKey('music-kind-sleep')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('music-kind-sleep')));
      await tester.pumpAndSettle();
      expect(find.text('Nothing here yet'), findsOneWidget);
    });

    testWidgets('a track plays in the chant player with its list', (
      tester,
    ) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(h.build(_library));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('track-2')));
      await tester.pumpAndSettle();
      expect(find.byType(ChantPlayerScreen), findsOneWidget);
      expect(h.engine.loaded?.trackId, '2');
      expect(h.state.tracks.map((t) => t.trackId), ['1', '2']);
      expect(h.music.played, ['2']);
      expect(find.text('Awakening Chant'), findsOneWidget);
    });

    testWidgets('the featured play button plays the playlist', (tester) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(h.build(_library));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('music-featured-play')));
      await tester.pumpAndSettle();
      expect(find.byType(ChantPlayerScreen), findsOneWidget);
      expect(h.state.tracks.map((t) => t.trackId), ['1', '2', '4']);
    });
  });

  group('5.16 Chant player', () {
    Future<Harness> openPlayer(WidgetTester tester, {Member? member}) async {
      final h = Harness();
      await tester.pumpWidget(h.build(_library, member: member ?? _member));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('track-1')));
      await tester.pumpAndSettle();
      return h;
    }

    testWidgets('repeat count plays the chant n times, then moves on', (
      tester,
    ) async {
      phone(tester);
      final h = await openPlayer(tester);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('chant-repeat-progress')))
            .data,
        '',
      );

      await tester.tap(find.byKey(const ValueKey('chant-repeat')));
      await tester.pumpAndSettle();
      expect(find.text('Repeat this chant'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('repeat-3')));
      await tester.pumpAndSettle();
      expect(h.state.repeatTarget, 3);
      expect(find.text('Repeat 1 of 3'), findsOneWidget);

      h.engine.finish();
      await tester.pumpAndSettle();
      expect(h.state.item?.trackId, '1');
      expect(find.text('Repeat 2 of 3'), findsOneWidget);
      expect(h.engines, hasLength(1));

      h.engine.finish();
      await tester.pumpAndSettle();
      expect(find.text('Repeat 3 of 3'), findsOneWidget);

      h.engine.finish();
      await tester.pumpAndSettle();
      expect(h.state.item?.trackId, '2');
      expect(h.state.repeatPass, 1);
      expect(find.text('Repeat 1 of 3'), findsOneWidget);
    });

    testWidgets('repeat forever never moves on', (tester) async {
      phone(tester);
      final h = await openPlayer(tester);
      h.container.read(mediaControllerProvider.notifier).setRepeat(0);
      await tester.pumpAndSettle();
      for (var i = 0; i < 4; i++) {
        h.engine.finish();
        await tester.pumpAndSettle();
      }
      expect(h.state.item?.trackId, '1');
      expect(find.text('Repeat 5 · until you stop'), findsOneWidget);
    });

    testWidgets('Words and Meaning tabs', (tester) async {
      phone(tester);
      await openPlayer(tester);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('chant-lyrics')),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Peace within, peace around'), findsOneWidget);
      await tester.tap(find.text('Meaning'));
      await tester.pumpAndSettle();
      expect(
        find.text('May I be calm, and the world with me.'),
        findsOneWidget,
      );
      expect(find.text('Peace within, peace around'), findsNothing);
    });

    testWidgets('add to playlist from the player', (tester) async {
      phone(tester);
      final h = await openPlayer(tester);
      await tester.tap(find.byKey(const ValueKey('chant-add-to-playlist')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('add-to-playlist-sheet')), findsOne);
      await tester.tap(find.byKey(const ValueKey('add-to-playlist-9')));
      await tester.pumpAndSettle();
      expect(h.music.added, [('9', 'track', '1')]);
      expect(find.text('Added to Before sleep'), findsOneWidget);
    });

    testWidgets('save sets the track saved', (tester) async {
      phone(tester);
      final h = await openPlayer(tester);
      await tester.tap(find.byKey(const ValueKey('chant-save')));
      await tester.pumpAndSettle();
      expect(h.music.savedCalls, [('track', '1', true)]);
      expect(find.text('Saved to your library'), findsOneWidget);
    });

    testWidgets('a guest is asked to sign in to save or add (D-124)', (
      tester,
    ) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(h.build(_library, member: null));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('track-1')));
      await tester.pumpAndSettle();
      // A guest's plays are not recorded.
      expect(h.music.played, isEmpty);

      await tester.tap(find.byKey(const ValueKey('chant-add-to-playlist')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('music-sign-in-sheet')), findsOne);
      expect(find.byKey(const ValueKey('add-to-playlist-sheet')), findsNothing);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('chant-save')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('music-sign-in-sheet')), findsOne);
      expect(h.music.savedCalls, isEmpty);
    });
  });

  group('5.17 Playlists', () {
    testWidgets('JCF playlists and the member\'s own', (tester) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(h.build(const PlaylistsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('FROM JCF'), findsOneWidget);
      expect(find.text('Morning Chants'), findsOneWidget);
      expect(find.text('Deep Rest'), findsOneWidget);
      expect(find.text('YOURS'), findsOneWidget);
      expect(find.text('Before sleep'), findsOneWidget);
      expect(find.byKey(const ValueKey('playlist-new')), findsOneWidget);
    });

    testWidgets('create, rename and delete with confirm', (tester) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(h.build(const PlaylistsScreen()));
      await tester.pumpAndSettle();

      // Create: an empty name is refused, then a real one opens it.
      await tester.tap(find.byKey(const ValueKey('playlist-new')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('playlist-name-save')));
      await tester.pumpAndSettle();
      expect(find.text('Give the playlist a name.'), findsOneWidget);
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('playlist-name-field')),
          matching: find.byType(EditableText),
        ),
        'Evening calm',
      );
      await tester.tap(find.byKey(const ValueKey('playlist-name-save')));
      await tester.pumpAndSettle();
      expect(h.music.created, ['Evening calm']);
      expect(find.byType(PlaylistDetailScreen), findsOneWidget);
      expect(find.text('This playlist is empty'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Rename.
      await tester.tap(find.byKey(const ValueKey('playlist-menu-9')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('playlist-rename')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('playlist-name-field')),
          matching: find.byType(EditableText),
        ),
        'Night',
      );
      await tester.tap(find.byKey(const ValueKey('playlist-name-save')));
      await tester.pumpAndSettle();
      expect(h.music.renamed, [('9', 'Night')]);
      expect(find.text('Night'), findsOneWidget);

      // Delete asks first; cancelling keeps it.
      await tester.tap(find.byKey(const ValueKey('playlist-menu-9')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('playlist-delete')));
      await tester.pumpAndSettle();
      expect(find.text('Delete “Night”?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(h.music.deleted, isEmpty);

      await tester.tap(find.byKey(const ValueKey('playlist-menu-9')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('playlist-delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('playlist-delete-confirm')));
      await tester.pumpAndSettle();
      expect(h.music.deleted, ['9']);
      expect(find.text('Night'), findsNothing);
      expect(find.text('Playlist deleted'), findsOneWidget);
    });

    testWidgets('a guest sees JCF playlists and a sign-in banner', (
      tester,
    ) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(h.build(const PlaylistsScreen(), member: null));
      await tester.pumpAndSettle();
      expect(find.text('Morning Chants'), findsOneWidget);
      expect(find.text('Make your own playlists'), findsOneWidget);
      expect(find.byKey(const ValueKey('playlist-new')), findsNothing);
      expect(find.text('Before sleep'), findsNothing);
    });
  });

  group('5.18 Playlist detail', () {
    testWidgets('count, length, size, and Play in order', (tester) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(h.build(const PlaylistDetailScreen(id: '5')));
      await tester.pumpAndSettle();
      expect(find.text('Morning Chants'), findsOneWidget);
      expect(find.text('3 chants · 15 min · Curated by JCF'), findsOneWidget);
      // 15,000,000 bytes.
      expect(find.text('Download all · 14 MB'), findsOneWidget);
      // No track here carries a download offer.
      await tester.tap(find.byKey(const ValueKey('playlist-download-all')));
      await tester.pump();
      expect(find.text("This can't be downloaded"), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('playlist-play')));
      await tester.pumpAndSettle();
      expect(h.state.tracks.map((t) => t.trackId), ['1', '2', '4']);
      expect(h.state.item?.trackId, '1');
    });

    testWidgets('Shuffle plays every entry in a shuffled order', (
      tester,
    ) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(
        h.build(const PlaylistDetailScreen(id: '5'), seed: 3),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('playlist-shuffle')));
      await tester.pumpAndSettle();
      final expected = ['1', '2', '4']..shuffle(Random(3));
      expect(h.state.tracks.map((t) => t.trackId).toList(), expected);
      expect(h.state.item?.trackId, expected.first);
    });

    testWidgets('own playlist: move down and remove', (tester) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(h.build(const PlaylistDetailScreen(id: '9')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Your playlist'), findsOneWidget);
      // A JCF playlist's save button is not on your own.
      expect(find.byKey(const ValueKey('playlist-save')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('entry-menu-11')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('entry-up')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('entry-down')));
      await tester.pumpAndSettle();
      expect(h.music.reorders, hasLength(1));
      expect(h.music.reorders.single.$1, '9');
      expect(h.music.reorders.single.$2, ['12', '11', '13']);
      final first = tester.getTopLeft(find.text('Awakening Chant')).dy;
      final second = tester.getTopLeft(find.text('Evening Peace')).dy;
      expect(first, lessThan(second));

      await tester.tap(find.byKey(const ValueKey('entry-menu-13')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('entry-remove')));
      await tester.pumpAndSettle();
      expect(h.music.removed, [('9', '13')]);
      expect(find.text('Breath of Light'), findsNothing);
      expect(find.text('Removed from Before sleep'), findsOneWidget);

      // Playing follows the new order.
      await tester.tap(find.byKey(const ValueKey('playlist-play')));
      await tester.pumpAndSettle();
      expect(h.state.tracks.map((t) => t.trackId), ['2', '1']);
    });

    testWidgets('a JCF playlist has no reorder, but add-to-playlist', (
      tester,
    ) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(h.build(const PlaylistDetailScreen(id: '5')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('entry-menu-11')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('entry-add-12')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add-to-playlist-9')));
      await tester.pumpAndSettle();
      expect(h.music.added, [('9', 'track', '2')]);
    });
  });

  group('5.22 Saved', () {
    testWidgets('grouped by kind, newest first', (tester) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(h.build(const SavedScreen()));
      await tester.pumpAndSettle();
      expect(find.text('All 3'), findsOneWidget);
      expect(find.text('Teachings'), findsOneWidget);
      expect(find.text('Music'), findsOneWidget);
      expect(find.text('Inspirations'), findsOneWidget);
      // Nothing saved of these kinds, so no chip.
      expect(find.text('Activities'), findsNothing);
      expect(find.text('Playlists'), findsNothing);

      final inspiration = tester.getTopLeft(find.text('Freedom begins within'));
      final teaching = tester.getTopLeft(
        find.text('A More Conscious Tomorrow'),
      );
      expect(inspiration.dy, lessThan(teaching.dy));
      expect(find.text('TEACHING · VIDEO'), findsOneWidget);
      expect(find.text('CHANT'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('saved-kind-track')));
      await tester.pumpAndSettle();
      expect(find.text('Awakening Chant'), findsOneWidget);
      expect(find.text('Freedom begins within'), findsNothing);
    });

    testWidgets('unsave with undo', (tester) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(h.build(const SavedScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('saved-remove-teaching:8')));
      await tester.pumpAndSettle();
      expect(h.saved.calls, [('teaching', '8', false)]);
      expect(find.text('A More Conscious Tomorrow'), findsNothing);
      expect(find.text('All 2'), findsOneWidget);
      expect(find.text('Removed from saved'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(h.saved.calls.last, ('teaching', '8', true));
      expect(find.text('A More Conscious Tomorrow'), findsOneWidget);
      expect(find.text('All 3'), findsOneWidget);
    });

    testWidgets('rows open their item', (tester) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(h.build(const SavedScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Freedom begins within'));
      await tester.pumpAndSettle();
      expect(find.text('route:/inspirations/freedom'), findsOneWidget);
    });

    testWidgets('a guest is asked to sign in (D-124)', (tester) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(h.build(const SavedScreen(), member: null));
      await tester.pumpAndSettle();
      expect(find.text('Sign in to see what you saved'), findsOneWidget);
      expect(find.text('All 3'), findsNothing);
    });
  });

  group('small screen at 1.6× text', () {
    Future<void> check(
      WidgetTester tester,
      Widget screen, {
      Future<void> Function(Harness h)? then,
    }) async {
      phone(tester, width: 320, height: 568);
      final h = Harness();
      await tester.pumpWidget(h.build(screen, textScale: 1.6));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      if (then != null) {
        await then(h);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    }

    testWidgets('library and chant player', (tester) async {
      await check(
        tester,
        _library,
        then: (h) async {
          await tester.tap(find.byKey(const ValueKey('track-1')));
          await tester.pumpAndSettle();
          h.container.read(mediaControllerProvider.notifier).setRepeat(3);
        },
      );
      expect(find.byType(ChantPlayerScreen), findsOneWidget);
    });

    testWidgets('playlists', (tester) async {
      await check(tester, const PlaylistsScreen());
    });

    testWidgets('playlist detail', (tester) async {
      await check(tester, const PlaylistDetailScreen(id: '9'));
    });

    testWidgets('saved', (tester) async {
      await check(tester, const SavedScreen());
    });

    testWidgets('music page with search', (tester) async {
      await check(
        tester,
        const MusicScreen(),
        then: (h) async {
          await tester.tap(find.byKey(const ValueKey('music-search-toggle')));
          await tester.pumpAndSettle();
          await tester.enterText(
            find.descendant(
              of: find.byKey(const ValueKey('music-search-field')),
              matching: find.byType(EditableText),
            ),
            'peace',
          );
          await tester.testTextInput.receiveAction(TextInputAction.search);
        },
      );
      expect(find.text('Evening Peace Chant'), findsOneWidget);
    });
  });
}
