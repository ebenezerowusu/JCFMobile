import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import 'notification_routes.dart';
import 'notifications_controller.dart';

/// The time on an inbox row: the clock today, the weekday this week, the
/// date before that.
String inboxTimeLabel(
  AppLocalizations t,
  String locale,
  DateTime when,
  DateTime now,
) {
  final local = when.toLocal();
  return switch (inboxDayOf(local, now)) {
    InboxDay.today => DateFormat.jm(locale).format(local),
    InboxDay.yesterday => t.timeYesterday,
    InboxDay.thisWeek => DateFormat.E(locale).format(local),
    InboxDay.earlier => DateFormat.MMMd(locale).format(local),
  };
}

/// Opens what a notification is about (13.3), or its detail screen when
/// it has nowhere else to go (13.4). Marks it read first.
void openNotification(
  BuildContext context,
  WidgetRef ref,
  AppNotification notification,
) {
  ref.read(inboxProvider.notifier).markRead(notification.id).ignore();
  final route = routeForNotificationData(notification.data);
  if (route != null) {
    context.push(route);
  } else {
    context.push('/notifications/${notification.id}', extra: notification);
  }
}

/// Notification inbox (design 13.3) with the options menu and "Mark all
/// as read" with Undo (13.6).
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key, this.now});

  /// Test seam for the day groups.
  final DateTime? now;

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  final _scroll = ScrollController();
  InboxFilter _filter = InboxFilter.all;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (!_scroll.hasClients) return;
      final p = _scroll.position;
      if (p.pixels >= p.maxScrollExtent - 400) {
        ref.read(inboxProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _markAll() async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final inbox = ref.read(inboxProvider.notifier);
    try {
      final ids = await inbox.markAllRead();
      if (ids.isEmpty) return;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(t.inboxMarkedRead(ids.length)),
          action: SnackBarAction(
            label: t.inboxUndo,
            onPressed: () => inbox.undoMarkAll(ids).catchError((_) {
              messenger.showSnackBar(SnackBar(content: Text(t.genericError)));
            }),
          ),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(t.genericError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final signedIn = ref.watch(isLoggedInProvider);
    final inbox = signedIn ? ref.watch(inboxProvider) : null;
    final unread = inbox?.asData?.value.unread ?? 0;

    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
              child: Row(
                children: [
                  JcfIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: t.back,
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go('/home'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        t.notificationsTitle,
                        style: JcfText.h2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  if (signedIn)
                    PopupMenuButton<String>(
                      key: const ValueKey('inbox-menu'),
                      tooltip: t.inboxMoreOptions,
                      icon: const Icon(
                        Icons.more_vert_rounded,
                        color: JcfColors.ink900,
                      ),
                      onSelected: (value) {
                        if (value == 'read') _markAll();
                        if (value == 'prefs') {
                          context.push('/notifications/preferences');
                        }
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'read',
                          enabled: unread > 0,
                          child: Row(
                            children: [
                              const Icon(Icons.done_rounded, size: 18),
                              const SizedBox(width: 10),
                              Flexible(child: Text(t.inboxMarkAllRead)),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'prefs',
                          child: Text(t.inboxPreferences),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            if (!signedIn)
              Expanded(
                child: ListView(
                  children: [
                    LearningPlaceholder(
                      icon: Icons.notifications_none_rounded,
                      title: t.inboxSignInTitle,
                      body: t.inboxSignInBody,
                      actionLabel: t.inboxSignIn,
                      onAction: () => context.push('/login'),
                    ),
                  ],
                ),
              )
            else ...[
              _chips(t, unread),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(inboxProvider);
                    await ref.read(inboxProvider.future);
                  },
                  child: inbox!.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (_, _) => ListView(
                      children: [
                        LearningPlaceholder(
                          icon: Icons.wifi_off_rounded,
                          title: t.inboxErrorTitle,
                          body: t.learnErrorBody,
                          actionLabel: t.learnRetry,
                          onAction: () => ref.invalidate(inboxProvider),
                        ),
                      ],
                    ),
                    data: (state) => _list(context, t, state),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _chips(AppLocalizations t, int unread) {
    final chips = [
      (InboxFilter.all, t.inboxFilterAll),
      (InboxFilter.unread, t.inboxFilterUnread(unread)),
      (InboxFilter.replies, t.inboxFilterReplies),
      (InboxFilter.reminders, t.inboxFilterReminders),
    ];
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return SizedBox(
      height: JcfSpacing.minTap + 12 * (scale - 1).clamp(0.0, 2.0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            for (final (filter, label) in chips) ...[
              if (filter != InboxFilter.all) const SizedBox(width: 8),
              JcfChip(
                label: label,
                selected: filter == _filter,
                onTap: () => setState(() => _filter = filter),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _list(BuildContext context, AppLocalizations t, InboxState state) {
    final items = state.filtered(_filter);
    if (items.isEmpty) {
      return ListView(
        children: [
          LearningPlaceholder(
            icon: Icons.notifications_none_rounded,
            title: _filter == InboxFilter.all && state.items.isEmpty
                ? t.inboxEmptyTitle
                : t.inboxFilteredEmpty,
            body: t.inboxEmptyBody,
          ),
        ],
      );
    }
    final now = widget.now ?? DateTime.now();
    final locale = Localizations.localeOf(context).toString();
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        for (final (day, rows) in groupByDay(items, now)) ...[
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 6),
            child: Semantics(
              header: true,
              child: Text(
                switch (day) {
                  InboxDay.today => t.inboxToday,
                  InboxDay.yesterday => t.timeYesterday,
                  InboxDay.thisWeek => t.inboxThisWeek,
                  InboxDay.earlier => t.inboxEarlier,
                }.toUpperCase(),
                style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
              ),
            ),
          ),
          for (final n in rows) ...[
            NotificationTile(
              notification: n,
              time: _time(t, locale, n, now),
              onTap: () => openNotification(context, ref, n),
            ),
            const SizedBox(height: 6),
          ],
        ],
        if (state.loadingMore)
          const Padding(
            padding: EdgeInsets.all(14),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2.2)),
          ),
      ],
    );
  }

  String _time(
    AppLocalizations t,
    String locale,
    AppNotification n,
    DateTime now,
  ) {
    final when = DateTime.tryParse(n.createdAt ?? '');
    return when == null ? '' : inboxTimeLabel(t, locale, when, now);
  }
}

/// One inbox row (13.3): the type's tile, title (bold while unread), body,
/// time and an unread dot.
class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.notification,
    required this.time,
    required this.onTap,
  });

  final AppNotification notification;
  final String time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final unread = !notification.isRead;
    final (icon, tone) = notificationLook(notification.type);
    return Semantics(
      button: true,
      label: [
        if (unread) t.inboxUnread,
        notification.title,
        if (notification.body.isNotEmpty) notification.body,
        if (time.isNotEmpty) time,
      ].join('. '),
      excludeSemantics: true,
      child: Material(
        color: unread ? JcfColors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          key: ValueKey('notification-${notification.id}'),
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  JcfIconTile(icon: icon, tone: tone, size: 40, rounded: true),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          notification.title,
                          style: JcfText.title.copyWith(
                            fontSize: 14.5,
                            fontWeight: unread
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                        if (notification.body.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            notification.body,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: JcfText.small,
                          ),
                        ],
                        if (time.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(time, style: JcfText.meta),
                        ],
                      ],
                    ),
                  ),
                  if (unread)
                    Container(
                      key: const ValueKey('inbox-unread-dot'),
                      margin: const EdgeInsetsDirectional.only(
                        start: 8,
                        top: 6,
                      ),
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: JcfColors.blue600,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
