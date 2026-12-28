import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../auth/auth_controller.dart';
import 'engagement_repository.dart';

/// The inbox's chips (13.3): All, Unread (n), Replies, Reminders.
enum InboxFilter { all, unread, replies, reminders }

/// Which preference topic a type belongs to, matching the server's
/// engagement/notify.py so the chips and the switches agree.
String notificationTopic(String type) => switch (type) {
  'guidance' ||
  'consultation' ||
  'session_question' ||
  'group' ||
  'volunteer_hours' ||
  'testimony' ||
  'profile_change_approved' ||
  'profile_change_declined' ||
  'membership_number_issued' ||
  'data_export_ready' ||
  'account_deletion_update' ||
  'problem_report_reply' => 'replies',
  'volunteer_shift' ||
  'level_open' ||
  'certificate_issued' ||
  'program_registration_confirmed' ||
  'program_payment' ||
  'program_waitlist' ||
  'event_reminder' => 'reminders',
  'donation_receipt' ||
  'monthly_gift_charged' ||
  'monthly_gift_failed' => 'giving',
  'order_paid' ||
  'order_ready_for_pickup' ||
  'order_out_for_delivery' ||
  'order_delivered' ||
  'order_refund' => 'shop',
  _ => 'announcements',
};

/// A type's tile (13.3): icon and colour family.
(IconData, JcfTone) notificationLook(String type) => switch (type) {
  'guidance' => (Icons.chat_bubble_outline_rounded, JcfTone.gold),
  'consultation' => (Icons.check_rounded, JcfTone.green),
  'program_registration_confirmed' => (Icons.check_rounded, JcfTone.green),
  'session_question' => (Icons.play_arrow_rounded, JcfTone.purple),
  'program_payment' => (Icons.favorite_border_rounded, JcfTone.blue),
  'level_open' => (Icons.self_improvement_rounded, JcfTone.blue),
  'certificate_issued' => (Icons.workspace_premium_outlined, JcfTone.gold),
  'program_waitlist' => (Icons.bed_outlined, JcfTone.teal),
  'centre_update' => (Icons.place_outlined, JcfTone.teal),
  'event_reminder' => (Icons.event_outlined, JcfTone.teal),
  'announcement' => (Icons.campaign_outlined, JcfTone.orange),
  'group' => (Icons.groups_outlined, JcfTone.purple),
  'volunteer_shift' => (Icons.volunteer_activism_outlined, JcfTone.green),
  'volunteer_hours' => (Icons.schedule_rounded, JcfTone.green),
  'testimony' => (Icons.format_quote_rounded, JcfTone.purple),
  'donation_receipt' => (Icons.receipt_long_rounded, JcfTone.rose),
  'monthly_gift_charged' => (Icons.autorenew_rounded, JcfTone.rose),
  'monthly_gift_failed' => (Icons.credit_card_off_rounded, JcfTone.orange),
  'order_paid' => (Icons.shopping_bag_outlined, JcfTone.green),
  'order_ready_for_pickup' => (Icons.storefront_outlined, JcfTone.green),
  'order_out_for_delivery' => (Icons.local_shipping_outlined, JcfTone.orange),
  'order_delivered' => (Icons.check_rounded, JcfTone.green),
  'order_refund' => (Icons.currency_exchange_rounded, JcfTone.orange),
  'profile_change_approved' => (Icons.how_to_reg_outlined, JcfTone.green),
  'profile_change_declined' => (Icons.person_off_outlined, JcfTone.orange),
  'membership_number_issued' => (Icons.badge_outlined, JcfTone.gold),
  'data_export_ready' => (Icons.download_done_rounded, JcfTone.green),
  'account_deletion_update' => (Icons.manage_accounts_outlined, JcfTone.rose),
  'problem_report_reply' => (Icons.support_agent_rounded, JcfTone.blue),
  _ => (Icons.mail_outline_rounded, JcfTone.blue),
};

/// The day group a notification falls in (13.3).
enum InboxDay { today, yesterday, thisWeek, earlier }

InboxDay inboxDayOf(DateTime when, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final local = when.toLocal();
  final day = DateTime(local.year, local.month, local.day);
  final days = today.difference(day).inDays;
  if (days <= 0) return InboxDay.today;
  if (days == 1) return InboxDay.yesterday;
  if (days < 7) return InboxDay.thisWeek;
  return InboxDay.earlier;
}

/// [items] in their day groups, newest first, empty groups left out.
List<(InboxDay, List<AppNotification>)> groupByDay(
  List<AppNotification> items,
  DateTime now,
) {
  final groups = <InboxDay, List<AppNotification>>{};
  for (final n in items) {
    final when = DateTime.tryParse(n.createdAt ?? '');
    final day = when == null ? InboxDay.earlier : inboxDayOf(when, now);
    groups.putIfAbsent(day, () => []).add(n);
  }
  return [
    for (final day in InboxDay.values)
      if (groups[day] != null) (day, groups[day]!),
  ];
}

class InboxState {
  const InboxState({
    this.items = const [],
    this.page = 1,
    this.hasMore = false,
    this.loadingMore = false,
  });

  final List<AppNotification> items;
  final int page;
  final bool hasMore;
  final bool loadingMore;

  int get unread => items.where((n) => !n.isRead).length;

  List<AppNotification> filtered(InboxFilter filter) => switch (filter) {
    InboxFilter.all => items,
    InboxFilter.unread => items.where((n) => !n.isRead).toList(),
    InboxFilter.replies =>
      items.where((n) => notificationTopic(n.type) == 'replies').toList(),
    InboxFilter.reminders =>
      items.where((n) => notificationTopic(n.type) == 'reminders').toList(),
  };

  InboxState copyWith({
    List<AppNotification>? items,
    int? page,
    bool? hasMore,
    bool? loadingMore,
  }) => InboxState(
    items: items ?? this.items,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
  );
}

/// The inbox (13.3): pages, read state, mark all read with Undo (13.6),
/// and delete (13.4). Local state follows the server only after each call
/// succeeds; the bell badge is refreshed after every change.
class InboxController extends AsyncNotifier<InboxState> {
  EngagementRepository get _repo => ref.read(engagementRepositoryProvider);

  @override
  Future<InboxState> build() async {
    ref.watch(authControllerProvider);
    final first = await _repo.notifications();
    return InboxState(items: first.results, hasMore: first.next != null);
  }

  void _set(List<AppNotification> items) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(items: items));
    ref.invalidate(unreadNotificationCountProvider);
  }

  List<AppNotification> get _items => state.asData?.value.items ?? const [];

  Future<void> loadMore() async {
    final current = state.asData?.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final next = await _repo.notifications(page: current.page + 1);
      final seen = {for (final n in current.items) n.id};
      state = AsyncData(
        current.copyWith(
          items: [
            ...current.items,
            ...next.results.where((n) => !seen.contains(n.id)),
          ],
          page: current.page + 1,
          hasMore: next.next != null,
          loadingMore: false,
        ),
      );
    } catch (_) {
      state = AsyncData(current.copyWith(loadingMore: false));
    }
  }

  /// Clears one dot; best effort (the tap still opens its target).
  Future<void> markRead(String id) async {
    final row = _items.where((n) => n.id == id).firstOrNull;
    if (row == null || row.isRead) return;
    try {
      await _repo.markRead(id);
      _set([for (final n in _items) n.id == id ? n.copyWith(isRead: true) : n]);
    } catch (_) {}
  }

  /// 13.6: marks everything read at once; returns the ids for Undo.
  Future<List<String>> markAllRead() async {
    final ids = await _repo.markAllNotificationsRead();
    final marked = ids.isEmpty
        ? {
            for (final n in _items)
              if (!n.isRead) n.id,
          }
        : ids.toSet();
    _set([
      for (final n in _items)
        marked.contains(n.id) ? n.copyWith(isRead: true) : n,
    ]);
    return marked.toList();
  }

  /// The Undo of 13.6.
  Future<void> undoMarkAll(List<String> ids) async {
    await _repo.markNotificationsUnread(ids);
    final back = ids.toSet();
    _set([
      for (final n in _items)
        back.contains(n.id) ? n.copyWith(isRead: false) : n,
    ]);
  }

  /// 13.4 Delete.
  Future<void> delete(String id) async {
    await _repo.deleteNotification(id);
    _set([
      for (final n in _items)
        if (n.id != id) n,
    ]);
  }
}

final inboxProvider =
    AsyncNotifierProvider.autoDispose<InboxController, InboxState>(
      InboxController.new,
    );

/// The 13.7 preferences, loaded once per visit.
final notificationPreferencesProvider =
    FutureProvider.autoDispose<NotificationPreferences>(
      (ref) =>
          ref.watch(engagementRepositoryProvider).notificationPreferences(),
    );
