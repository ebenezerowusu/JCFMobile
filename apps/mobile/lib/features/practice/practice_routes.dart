import 'package:go_router/go_router.dart';

import '../certificates/certificate_routes.dart';

import 'journey_models.dart' show isLevelId;
import 'journey_screens.dart';
import 'practice_calendar_screen.dart';
import 'practice_complete_screen.dart';
import 'practice_detail_screen.dart';
import 'practice_history_screen.dart';
import 'practice_reminders_screen.dart';
import 'practice_repository.dart';
import 'practice_screen.dart';
import 'practice_session.dart';
import 'practice_session_screen.dart';
import 'practice_stats_screen.dart';
import 'practice_streak_screen.dart';
import 'practice_timer_screen.dart';
import 'practice_tracker_screen.dart';
import 'student_progress_screen.dart';

/// The Practice tab's own pages, under `/practice` (designs 6.1–6.3,
/// 6.7–6.18). Fixed paths come before ':slug', which would
/// otherwise take them.
List<GoRoute> practiceTabRoutes() => [
  GoRoute(path: 'library', builder: (_, _) => const PracticeLibraryScreen()),
  GoRoute(path: 'tracker', builder: (_, _) => const PracticeTrackerScreen()),
  GoRoute(path: 'calendar', builder: (_, _) => const PracticeCalendarScreen()),
  GoRoute(path: 'streak', builder: (_, _) => const PracticeStreakScreen()),
  GoRoute(path: 'stats', builder: (_, _) => const PracticeStatsScreen()),
  GoRoute(path: 'history', builder: (_, _) => const PracticeHistoryScreen()),
  GoRoute(
    path: 'reminders',
    builder: (_, _) => const PracticeRemindersScreen(),
  ),
  // The InnerSpace journey (6.11–6.14, 6.18) and student progress (6.15).
  GoRoute(
    path: 'journey',
    builder: (_, _) => const JourneyScreen(),
    routes: [
      GoRoute(
        path: 'completed',
        builder: (_, _) => const CompletedLevelsScreen(),
      ),
      GoRoute(
        path: 'levels/:id',
        // JIVA level ids are UUIDs; an old numeric link goes to the map.
        redirect: (_, state) => isLevelId(state.pathParameters['id'] ?? '')
            ? null
            : '/practice/journey',
        builder: (_, state) =>
            LevelDetailScreen(id: state.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'lessons',
            builder: (_, state) =>
                LevelLessonsScreen(id: state.pathParameters['id']!),
          ),
        ],
      ),
    ],
  ),
  GoRoute(path: 'progress', builder: (_, _) => const StudentProgressScreen()),
  // Certificates (6.19–6.21).
  certificateTabRoute(),
  GoRoute(
    path: ':slug',
    builder: (_, state) => PracticeDetailScreen(
      slug: state.pathParameters['slug']!,
      initial: state.extra is Practice ? state.extra as Practice : null,
    ),
  ),
];

/// Full-screen session pages above the tab bar (designs 6.4–6.6).
List<GoRoute> practiceSessionRoutes() => [
  GoRoute(
    path: '/practice-session/:slug',
    builder: (_, state) => PracticeSessionScreen(
      slug: state.pathParameters['slug']!,
      initial: state.extra is Practice ? state.extra as Practice : null,
    ),
  ),
  GoRoute(
    path: '/practice-timer',
    builder: (_, state) => PracticeTimerScreen(
      practice: state.extra is Practice ? state.extra as Practice : null,
    ),
  ),
  GoRoute(
    path: '/practice-complete',
    redirect: (_, state) =>
        state.extra is PracticeCompletion ? null : '/practice',
    builder: (_, state) =>
        PracticeCompleteScreen(completion: state.extra! as PracticeCompletion),
  ),
  GoRoute(path: '/practice-log', builder: (_, _) => const PracticeLogScreen()),
];
