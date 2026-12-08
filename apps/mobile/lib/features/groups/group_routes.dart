import 'package:go_router/go_router.dart';

import 'group_detail_screen.dart';
import 'group_models.dart';
import 'groups_screens.dart';

/// Groups (design 15). Fixed paths before `/groups/:id`.
String? _badId(GoRouterState state) =>
    int.tryParse(state.pathParameters['id'] ?? '') == null ? '/groups' : null;

int _id(GoRouterState state) => int.parse(state.pathParameters['id']!);

final groupRoutes = <RouteBase>[
  GoRoute(path: '/groups', builder: (_, _) => const GroupsDirectoryScreen()),
  GoRoute(path: '/groups/mine', builder: (_, _) => const MyGroupsScreen()),
  GoRoute(
    path: '/groups/:id',
    redirect: (_, state) => _badId(state),
    builder: (_, state) => GroupDetailScreen(groupId: _id(state)),
    routes: [
      GoRoute(
        path: 'request',
        builder: (_, state) => GroupRequestScreen(groupId: _id(state)),
      ),
      GoRoute(
        path: 'sent',
        builder: (_, state) => GroupRequestSentScreen(
          groupId: _id(state),
          initial: state.extra is Group ? state.extra as Group : null,
        ),
      ),
      GoRoute(
        path: 'members',
        builder: (_, state) => GroupMembersScreen(groupId: _id(state)),
      ),
    ],
  ),
];
