import 'package:go_router/go_router.dart';

import 'give_pay.dart';
import 'give_receipt_screen.dart';
import 'give_screens.dart';
import 'monthly_screens.dart';
import 'my_giving_screens.dart';

/// Giving (design 18). Fixed paths before parameters.
int? _int(GoRouterState state, String key) =>
    int.tryParse(state.pathParameters[key] ?? '');

final _reference = RegExp(r'^[A-Za-z0-9][A-Za-z0-9_-]{2,99}$');

/// A JIVA id (a UUID).
final _id = RegExp(r'^[0-9A-Za-z-]{1,64}$');
final _slug = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');

final giveRoutes = <RouteBase>[
  GoRoute(path: '/give', builder: (_, _) => const GiveHomeScreen()),
  GoRoute(
    path: '/give/causes',
    builder: (_, state) =>
        GiveCausesScreen(pick: state.uri.queryParameters['pick'] == '1'),
  ),
  GoRoute(
    path: '/give/causes/:slug',
    redirect: (_, state) => _slug.hasMatch(state.pathParameters['slug'] ?? '')
        ? null
        : '/give/causes',
    builder: (_, state) => GiveCauseScreen(slug: state.pathParameters['slug']!),
  ),
  GoRoute(
    path: '/give/amount',
    builder: (_, state) =>
        GiveAmountScreen(monthly: state.uri.queryParameters['monthly'] == '1'),
  ),
  GoRoute(path: '/give/details', builder: (_, _) => const GiveDetailsScreen()),
  GoRoute(path: '/give/pay', builder: (_, _) => const GivePayScreen()),
  GoRoute(
    path: '/give/receipt/:reference',
    redirect: (_, state) =>
        _reference.hasMatch(state.pathParameters['reference'] ?? '')
        ? null
        : '/give',
    builder: (_, state) =>
        GiveReceiptScreen(reference: state.pathParameters['reference']),
  ),
  GoRoute(path: '/give/monthly', builder: (_, _) => const MonthlyPlansScreen()),
  GoRoute(
    path: '/give/monthly/setup',
    builder: (_, _) => const MonthlySetupScreen(),
  ),
  GoRoute(
    path: '/give/monthly/pay',
    builder: (_, _) => const MonthlyPayScreen(),
  ),
  GoRoute(
    path: '/give/monthly/manage',
    builder: (_, _) => const MonthlyManageScreen(),
  ),
  GoRoute(path: '/give/mine', builder: (_, _) => const MyGivingScreen()),
  GoRoute(
    path: '/give/mine/history',
    builder: (_, _) => const GivingHistoryScreen(),
  ),
  GoRoute(
    path: '/give/mine/summary/:year',
    redirect: (_, state) =>
        (_int(state, 'year') ?? 0) >= 2000 ? null : '/give/mine',
    builder: (_, state) => GivingYearScreen(year: _int(state, 'year')!),
  ),
  GoRoute(
    path: '/give/mine/gifts/:id',
    redirect: (_, state) =>
        _id.hasMatch(state.pathParameters['id'] ?? '') ? null : '/give/mine',
    builder: (_, state) =>
        GiftDetailScreen(giftId: state.pathParameters['id']!),
  ),
  GoRoute(
    path: '/give/mine/gifts/:id/receipt',
    redirect: (_, state) =>
        _id.hasMatch(state.pathParameters['id'] ?? '') ? null : '/give/mine',
    builder: (_, state) =>
        GiveReceiptScreen(giftId: state.pathParameters['id']),
  ),
];
