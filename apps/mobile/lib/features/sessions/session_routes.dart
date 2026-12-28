import 'package:go_router/go_router.dart';

import 'ask_question_screen.dart';
import 'attendance_screen.dart';
import 'join_meeting_screen.dart';
import 'question_screens.dart';
import 'questions_screen.dart';
import 'recording_screen.dart';
import 'session_detail_screen.dart';
import 'session_models.dart';
import 'session_reminders_screen.dart';
import 'sessions_screen.dart';

/// Online Q&A & meetings (design 10). The fixed `/sessions/questions/…`
/// paths come before `/sessions/:id` so they are not read as an id.
/// Ids are JIVA's event and question ids (sessions also open by slug).
String? _badId(GoRouterState state, String key) =>
    (state.pathParameters[key] ?? '').isEmpty ? '/sessions' : null;

String _id(GoRouterState state, [String key = 'id']) =>
    state.pathParameters[key]!;

final sessionRoutes = <RouteBase>[
  GoRoute(path: '/sessions', builder: (_, _) => const SessionsScreen()),
  GoRoute(
    path: '/sessions/questions/mine',
    builder: (_, _) => const MyQuestionsScreen(),
  ),
  GoRoute(
    path: '/sessions/questions/upvoted',
    builder: (_, _) => const UpvotedQuestionsScreen(),
  ),
  GoRoute(
    path: '/sessions/questions/:qid',
    redirect: (_, state) => _badId(state, 'qid'),
    builder: (_, state) => QuestionDetailScreen(questionId: _id(state, 'qid')),
  ),
  GoRoute(
    path: '/sessions/:id',
    redirect: (_, state) => _badId(state, 'id'),
    builder: (_, state) => SessionDetailScreen(sessionId: _id(state)),
    routes: [
      GoRoute(
        path: 'ask',
        builder: (_, state) => AskQuestionScreen(
          sessionId: _id(state),
          editing: state.extra is SessionQuestion
              ? state.extra as SessionQuestion
              : null,
        ),
      ),
      GoRoute(
        path: 'questions',
        builder: (_, state) => QuestionsScreen(sessionId: _id(state)),
      ),
      GoRoute(
        path: 'join',
        builder: (_, state) => JoinMeetingScreen(sessionId: _id(state)),
      ),
      GoRoute(
        path: 'attendance',
        builder: (_, state) => AttendanceScreen(
          sessionId: _id(state),
          args: state.extra is AttendanceArgs
              ? state.extra as AttendanceArgs
              : null,
        ),
      ),
      GoRoute(
        path: 'recording',
        builder: (_, state) {
          final t = int.tryParse(state.uri.queryParameters['t'] ?? '');
          return RecordingScreen(
            sessionId: _id(state),
            startAt: t == null || t < 0 ? null : Duration(seconds: t),
          );
        },
      ),
      GoRoute(
        path: 'reminders',
        builder: (_, state) => SessionRemindersScreen(sessionId: _id(state)),
      ),
    ],
  ),
];
