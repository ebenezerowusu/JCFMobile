import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart' show Announcement, AppNotification;

import '../features/activities/activities_screen.dart';
import '../features/activities/activity_models.dart' show Activity;
import '../features/events/centre_events_screen.dart';
import '../features/events/event_detail_screen.dart';
import '../features/events/special_days_screen.dart';
import '../features/alarm/wake_alarm_screen.dart';
import '../features/downloads/download_manager_screen.dart';
import '../features/downloads/downloads_screen.dart';
import '../features/wallpapers/wallpapers_screen.dart';
import '../features/auth/session_expired_screen.dart';
import '../features/auth/sign_up_screen.dart';
import '../features/auth/signin_identifier_screen.dart';
import '../features/donations/give_routes.dart';
import '../features/shop/shop_routes.dart';
import '../features/engagement/announcements_screen.dart';
import '../features/consultations/consultation_routes.dart';
import '../features/guidance/guidance_routes.dart';
import '../features/groups/group_routes.dart';
import '../features/testimonies/testimony_routes.dart';
import '../features/volunteer/volunteer_routes.dart';
import '../features/engagement/notifications_screen.dart';
import '../features/engagement/notification_detail_screen.dart';
import '../features/engagement/notification_preferences_screen.dart';
import '../features/engagement/announcement_detail_screen.dart';
import '../features/centres/centre_detail_screen.dart';
import '../features/centres/centre_finder_screen.dart';
import '../features/centres/centre_models.dart' show Centre;
import '../features/notifications/notification_permission_screen.dart';
import '../features/notifications/notification_permission_state.dart';
import '../features/home/home_screen.dart';
import '../features/inspiration/inspiration_detail_screen.dart';
import '../features/inspiration/share_card/share_card_screen.dart';
import '../features/live/live_hub_screen.dart';
import '../features/live/live_player_screen.dart';
import '../features/live/replay_screens.dart';
import '../features/learning/continue_learning_screen.dart';
import '../features/lessons/content_language_screen.dart';
import '../features/lessons/course_screens.dart';
import '../features/lessons/learn_home_screen.dart';
import '../features/lessons/learn_progress_screens.dart';
import '../features/lessons/written_reader_screen.dart';
import '../features/player/audio_player_screen.dart';
import '../features/player/video_player_screen.dart';
import '../features/lessons/learn_search_screen.dart';
import '../features/lessons/lesson_detail_screen.dart';
import '../features/lessons/library_view.dart';
import '../features/more/quick_actions_screen.dart';
import '../features/music/chant_player_screen.dart';
import '../features/music/music_library_view.dart';
import '../features/music/playlist_screens.dart';
import '../features/saved/saved_screen.dart';
import '../features/language_selection/language_selection_controller.dart';
import '../features/language_selection/language_selection_screen.dart';
import '../features/certificates/certificate_routes.dart';
import '../features/practice/practice_routes.dart';
import '../features/practice/practice_screen.dart';
import '../features/onboarding/path_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/splash/startup_splash_screen.dart';

import '../features/welcome/legal_screen.dart';
import '../features/welcome/welcome_screen.dart';
import '../features/welcome/access_choice_screen.dart';
import '../features/profile/profile_routes.dart';
import '../features/programs/program_detail_screen.dart';
import '../features/programs/programs_screen.dart';
import '../features/programs/program_routes.dart';
import '../features/programs/program_schedule_screen.dart';
import '../features/programs/registration_routes.dart';
import '../features/search/search_screen.dart';
import '../features/sessions/session_routes.dart';
import '../features/settings/settings_screen.dart';
import '../features/support/support_routes.dart';
import 'shell.dart';

final _homeNav = GlobalKey<NavigatorState>();
final _lessonsNav = GlobalKey<NavigatorState>();
final _practiceNav = GlobalKey<NavigatorState>();
final _programsNav = GlobalKey<NavigatorState>();
final _moreNav = GlobalKey<NavigatorState>();

/// The app's router. Module-level so non-widget code (e.g. the session-
/// expired handler) can navigate; created once — recreating it on rebuild
/// would reset navigation to the splash screen.
final appRouter = createRouter();

GoRouter createRouter() {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const StartupSplashScreen()),
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      GoRoute(
        path: '/access-choice',
        builder: (_, _) => const AccessChoiceScreen(),
      ),
      GoRoute(
        path: '/legal/terms',
        builder: (_, _) => const LegalScreen(kind: 'terms'),
      ),
      GoRoute(
        path: '/legal/privacy',
        builder: (_, _) => const LegalScreen(kind: 'privacy'),
      ),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      // First launch has nowhere to go back to; Settings does.
      GoRoute(
        path: '/language-selection',
        builder: (_, _) => const LanguageSelectionScreen(
          mode: LanguageSelectionMode.firstLaunch,
        ),
      ),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(
        path: '/settings/language',
        builder: (_, _) =>
            const LanguageSelectionScreen(mode: LanguageSelectionMode.settings),
      ),
      GoRoute(path: '/path', builder: (_, _) => const PathScreen()),
      // The notification primer. `next` is validated against an allowlist
      // inside the screen, so a deep link cannot aim it anywhere.
      GoRoute(
        path: '/notification-permission',
        builder: (_, state) => NotificationPermissionScreen(
          entryPoint: NotificationPermissionEntryPoint.onboarding,
          returnRoute: state.uri.queryParameters['next'],
        ),
      ),
      GoRoute(
        path: '/settings/notifications',
        builder: (_, _) => const NotificationPermissionScreen(
          entryPoint: NotificationPermissionEntryPoint.settings,
        ),
      ),
      // The former opt-in screen, which recorded a "yes" without ever
      // asking the operating system. Kept as a redirect so stored links
      // still land somewhere sensible.
      GoRoute(
        path: '/stay-connected',
        redirect: (_, _) => '/notification-permission',
      ),
      GoRoute(
        path: '/session-expired',
        builder: (_, _) => const SessionExpiredScreen(),
      ),
      // Sign-in is by email (the JIVA API's identity): /login opens the
      // email screen directly, and old phone links land there too.
      GoRoute(
        path: '/login',
        builder: (_, _) => const SignInIdentifierScreen(),
      ),
      GoRoute(path: '/signup', builder: (_, _) => const SignUpScreen()),
      GoRoute(path: '/login/phone', redirect: (_, _) => '/login'),
      GoRoute(path: '/login/email', redirect: (_, _) => '/login'),
      // Notifications (design 13.3–13.7). Fixed paths before ':id'.
      GoRoute(
        path: '/notifications',
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/notifications/preferences',
        builder: (_, _) => const NotificationPreferencesScreen(),
      ),
      GoRoute(
        path: '/notifications/:id',
        redirect: (_, state) =>
            int.tryParse(state.pathParameters['id'] ?? '') == null
            ? '/notifications'
            : null,
        builder: (_, state) => NotificationDetailScreen(
          id: int.parse(state.pathParameters['id']!),
          initial: state.extra is AppNotification
              ? state.extra as AppNotification
              : null,
        ),
      ),
      // Consultations (design 11) and guidance requests (design 12).
      ...consultationRoutes,
      ...guidanceRoutes,
      // Groups, volunteering and testimonies (designs 15–17).
      ...groupRoutes,
      ...volunteerRoutes,
      ...testimonyRoutes,
      // Giving (design 18).
      ...giveRoutes,
      ...shopRoutes,
      // Profile & membership (design 20).
      ...profileRoutes,
      // Settings and help (designs 21–22).
      ...settingsSupportRoutes,
      GoRoute(
        path: '/learning',
        builder: (_, _) => const ContinueLearningScreen(),
      ),
      GoRoute(
        path: '/learning/continue',
        builder: (_, _) => const ContinueLearningScreen(),
      ),
      GoRoute(path: '/activities', builder: (_, _) => const ActivitiesScreen()),
      // Event detail (design 8.3): a full page. `extra` carries the row
      // already in hand; `?on=YYYY-MM-DD` keeps a repeating event on the
      // day that was opened.
      GoRoute(
        path: '/activities/:id',
        redirect: (_, state) =>
            int.tryParse(state.pathParameters['id'] ?? '') == null
            ? '/activities'
            : null,
        builder: (_, state) => EventDetailScreen(
          activityId: int.parse(state.pathParameters['id']!),
          initial: state.extra is Activity ? state.extra as Activity : null,
          on: DateTime.tryParse(state.uri.queryParameters['on'] ?? ''),
        ),
      ),
      // The centre finder (design 14.1–14.9).
      GoRoute(path: '/centres', builder: (_, _) => const CentreFinderScreen()),
      GoRoute(
        path: '/centres/:id',
        redirect: (_, state) =>
            int.tryParse(state.pathParameters['id'] ?? '') == null
            ? '/centres'
            : null,
        builder: (_, state) => CentreDetailScreen(
          id: int.parse(state.pathParameters['id']!),
          fromList: state.extra is Centre ? state.extra as Centre : null,
        ),
        routes: [
          GoRoute(
            path: 'times',
            builder: (_, state) =>
                CentreTimesScreen(id: int.parse(state.pathParameters['id']!)),
          ),
          GoRoute(
            path: 'contact',
            builder: (_, state) =>
                CentreContactScreen(id: int.parse(state.pathParameters['id']!)),
          ),
        ],
      ),
      // A centre's events (design 8.6, 14.10).
      GoRoute(
        path: '/centres/:id/events',
        redirect: (_, state) =>
            int.tryParse(state.pathParameters['id'] ?? '') == null
            ? '/activities'
            : null,
        builder: (_, state) => CentreEventsScreen(
          centreId: int.parse(state.pathParameters['id']!),
        ),
      ),
      // Observances & special days (design 8.7).
      GoRoute(
        path: '/events/special-days',
        builder: (_, _) => const SpecialDaysScreen(),
      ),
      GoRoute(
        path: '/announcements',
        builder: (_, _) => const AnnouncementsScreen(),
      ),
      // Pinned (13.5) and one announcement (13.2).
      GoRoute(
        path: '/announcements/pinned',
        builder: (_, _) => const PinnedAnnouncementsScreen(),
      ),
      GoRoute(
        path: '/announcements/:id',
        redirect: (_, state) =>
            int.tryParse(state.pathParameters['id'] ?? '') == null
            ? '/announcements'
            : null,
        builder: (_, state) => AnnouncementDetailScreen(
          id: int.parse(state.pathParameters['id']!),
          initial: state.extra is Announcement
              ? state.extra as Announcement
              : null,
        ),
      ),
      GoRoute(path: '/search', builder: (_, _) => const SearchScreen()),
      // Live streaming & replays (design 9). The fixed paths come before
      // `/live/:eventId` so they are not read as an event id.
      GoRoute(path: '/live', builder: (_, _) => const LiveHubScreen()),
      GoRoute(
        path: '/live/upcoming',
        builder: (_, _) => const UpcomingStreamsScreen(),
      ),
      GoRoute(
        path: '/live/replays',
        builder: (_, _) => const ReplayLibraryScreen(),
      ),
      GoRoute(
        path: '/live/replays/:id',
        redirect: (_, state) =>
            int.tryParse(state.pathParameters['id'] ?? '') == null
            ? '/live/replays'
            : null,
        builder: (_, state) =>
            ReplayDetailScreen(eventId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/live/replays/:id/play',
        redirect: (_, state) =>
            int.tryParse(state.pathParameters['id'] ?? '') == null
            ? '/live/replays'
            : null,
        builder: (_, state) {
          final t = int.tryParse(state.uri.queryParameters['t'] ?? '');
          return ReplayPlayerScreen(
            eventId: int.parse(state.pathParameters['id']!),
            startAt: t == null || t < 0 ? null : Duration(seconds: t),
          );
        },
      ),
      // Focused live player; no bottom navigation on this route.
      // `?tab=questions` opens on the Questions tab (design 10.9).
      GoRoute(
        path: '/live/:eventId',
        builder: (_, state) => LivePlayerScreen(
          eventId: int.tryParse(state.pathParameters['eventId'] ?? '') ?? 0,
          openQuestions: state.uri.queryParameters['tab'] == 'questions',
        ),
      ),
      // Online Q&A & meetings (design 10).
      ...sessionRoutes,
      // The full players and the reader (Learn phase 2): no bottom
      // navigation. The players are views of the one media controller;
      // leaving them keeps playback going in the mini player.
      GoRoute(
        path: '/player/video',
        builder: (_, _) => const VideoPlayerScreen(),
      ),
      GoRoute(
        path: '/player/audio',
        builder: (_, _) => const AudioPlayerScreen(),
      ),
      // The chant player (design 5.16): Music & chants and playlists.
      GoRoute(
        path: '/player/chant',
        builder: (_, _) => const ChantPlayerScreen(),
      ),
      // Practice session, timer, complete & log (designs 6.4–6.6).
      ...practiceSessionRoutes(),
      // Certificate verification (6.22): scanner and /verify/<code>.
      ...verifyRoutes(),
      // The wake-up chant alarm (design 5.19): full screen, no bottom
      // navigation. `?track=` comes from "Use as wake-up chant".
      GoRoute(
        path: '/alarm',
        builder: (_, state) => WakeAlarmScreen(
          trackId: int.tryParse(state.uri.queryParameters['track'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/read/:slug',
        builder: (_, state) => WrittenReaderScreen(
          slug: state.pathParameters['slug']!,
          courseSlug: state.uri.queryParameters['course'],
        ),
      ),
      // Accepts an id or a slug, so public deep links open the same screen.
      GoRoute(
        path: '/inspirations/:identifier',
        builder: (_, state) => InspirationDetailScreen(
          identifier: state.pathParameters['identifier']!,
        ),
        routes: [
          GoRoute(
            path: 'share-card',
            builder: (_, state) => ShareCardScreen(
              identifier: state.pathParameters['identifier']!,
            ),
          ),
        ],
      ),
      // Programme QR cards (design 7.23): full screen, no bottom navigation.
      registrationCardsTopRoute(),
      // Paying (7.17–7.21) and the confirmation (7.22): full screen.
      ...registrationPaymentTopRoutes(),
      // The registration wizard (7.8–7.16): full screen.
      registrationWizardTopRoute(),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            HomeShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            navigatorKey: _homeNav,
            routes: [
              GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _lessonsNav,
            routes: [
              GoRoute(
                path: '/lessons',
                builder: (_, _) => const LearnHomeScreen(),
                routes: [
                  // Fixed paths before ':slug', which would otherwise
                  // take them as a teaching's slug.
                  GoRoute(
                    path: 'library',
                    builder: (_, state) {
                      final q = state.uri.queryParameters;
                      return LibraryScreen(
                        seriesSlug: q['series'],
                        title: q['title'],
                        topic: q['topic'],
                        freeOnly: q['free'] == '1',
                      );
                    },
                  ),
                  GoRoute(
                    path: 'search',
                    builder: (_, _) => const LearnSearchScreen(),
                  ),
                  GoRoute(
                    path: 'languages',
                    builder: (_, _) => const ContentLanguageScreen(),
                  ),
                  GoRoute(
                    path: 'continue',
                    builder: (_, _) => const ContinueListScreen(),
                  ),
                  GoRoute(
                    path: 'history',
                    builder: (_, _) => const HistoryScreen(),
                  ),
                  // Music & chants, playlists, saved (designs 5.15–5.18,
                  // 5.22).
                  GoRoute(
                    path: 'music',
                    builder: (_, _) => const MusicScreen(),
                  ),
                  GoRoute(
                    path: 'playlists',
                    builder: (_, _) => const PlaylistsScreen(),
                    routes: [
                      GoRoute(
                        path: ':id',
                        builder: (_, state) => PlaylistDetailScreen(
                          id:
                              int.tryParse(state.pathParameters['id'] ?? '') ??
                              0,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'saved',
                    builder: (_, _) => const SavedScreen(),
                  ),
                  // Downloads and Manage downloads (designs 5.20, 5.21).
                  GoRoute(
                    path: 'downloads',
                    builder: (_, _) => const DownloadsScreen(),
                    routes: [
                      GoRoute(
                        path: 'manage',
                        builder: (_, _) => const DownloadManagerScreen(),
                      ),
                    ],
                  ),
                  // Wallpapers & media kit (designs 5.25, 5.26).
                  GoRoute(
                    path: 'wallpapers',
                    builder: (_, state) => WallpapersScreen(
                      mediaKit: state.uri.queryParameters['tab'] == 'media-kit',
                    ),
                  ),
                  // Courses (designs 5.10, 5.12).
                  GoRoute(
                    path: 'series/:slug',
                    builder: (_, state) =>
                        SeriesDetailScreen(slug: state.pathParameters['slug']!),
                    routes: [
                      GoRoute(
                        path: 'progress',
                        builder: (_, state) => CourseProgressScreen(
                          slug: state.pathParameters['slug']!,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: ':slug',
                    // `?course=` when opened from a course (design 5.11).
                    builder: (_, state) => LessonDetailScreen(
                      slug: state.pathParameters['slug']!,
                      courseSlug: state.uri.queryParameters['course'],
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _practiceNav,
            routes: [
              GoRoute(
                path: '/practice',
                builder: (_, _) => const PracticeScreen(),
                // Library and practice pages (designs 6.2, 6.3).
                routes: practiceTabRoutes(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _programsNav,
            routes: [
              GoRoute(
                path: '/programs',
                builder: (_, _) => const ProgramsScreen(),
                routes: [
                  // My registrations (7.24–7.28), before ':slug'.
                  myRegistrationsTabRoute(),
                  // Search, finder and lists (7.2–7.5), before ':slug'.
                  ...programDiscoverRoutes(),
                  GoRoute(
                    path: ':slug',
                    builder: (_, state) => ProgramDetailScreen(
                      slug: state.pathParameters['slug']!,
                    ),
                    // The schedule (7.7).
                    routes: [programScheduleChildRoute()],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _moreNav,
            routes: [
              GoRoute(
                path: '/more',
                builder: (_, _) => const QuickActionsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
