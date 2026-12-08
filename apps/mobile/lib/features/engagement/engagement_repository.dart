import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_models/jcf_models.dart';

import '../../core/providers.dart';
import '../auth/auth_controller.dart';

class EngagementRepository {
  EngagementRepository(this._dio);
  final Dio _dio;

  /// One page of announcements, filtered on the server so a chip applies
  /// to every page (`audience`: everyone | members | students | centre;
  /// anything else, or null, is all of them).
  Future<Paginated<Announcement>> announcements({
    String? audience,
    int page = 1,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'announcements/',
      queryParameters: {
        if (audience != null && audience != 'all') 'audience': audience,
        if (page > 1) 'page': page,
      },
    );
    return Paginated.fromJson(res.data!, Announcement.fromJson);
  }

  /// "Mark all read": every announcement the caller can see.
  Future<void> markAllAnnouncementsRead() async {
    await _dio.post('announcements/read-all/');
  }

  /// One page of the inbox (13.3), newest first.
  Future<Paginated<AppNotification>> notifications({int page = 1}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'notifications/',
      queryParameters: {if (page > 1) 'page': page},
    );
    return Paginated.fromJson(res.data!, AppNotification.fromJson);
  }

  /// One notification (13.4), for a detail opened without its row.
  Future<AppNotification> notification(int id) async {
    final res = await _dio.get<Map<String, dynamic>>('notifications/$id/');
    return AppNotification.fromJson(res.data!);
  }

  /// "Mark all as read" (13.6): the ids it marked, for Undo.
  Future<List<int>> markAllNotificationsRead() async {
    final res = await _dio.post<Map<String, dynamic>>(
      'notifications/read-all/',
    );
    return [
      for (final id in (res.data?['ids'] as List? ?? const []))
        if (id is int) id,
    ];
  }

  /// The Undo of 13.6: puts exactly these back to unread.
  Future<void> markNotificationsUnread(List<int> ids) async {
    await _dio.post('notifications/mark-unread/', data: {'ids': ids});
  }

  /// 13.4 "Delete".
  Future<void> deleteNotification(int id) async {
    await _dio.delete('notifications/$id/');
  }

  /// The push preferences (13.7, D-86), kept on the server.
  Future<NotificationPreferences> notificationPreferences() async {
    final res = await _dio.get<Map<String, dynamic>>(
      'notifications/preferences/',
    );
    return NotificationPreferences.fromJson(res.data!);
  }

  Future<NotificationPreferences> updateNotificationPreferences(
    Map<String, Object> changes,
  ) async {
    final res = await _dio.patch<Map<String, dynamic>>(
      'notifications/preferences/',
      data: changes,
    );
    return NotificationPreferences.fromJson(res.data!);
  }

  /// One announcement (13.2), e.g. for a notification tap.
  Future<Announcement> announcement(int id) async {
    final res = await _dio.get<Map<String, dynamic>>('announcements/$id/');
    return Announcement.fromJson(res.data!);
  }

  /// What is pinned now (13.5).
  Future<List<Announcement>> pinnedAnnouncements() async {
    final res = await _dio.get<Map<String, dynamic>>(
      'announcements/',
      queryParameters: {'pinned': 1},
    );
    return Paginated.fromJson(res.data!, Announcement.fromJson).results;
  }

  /// Unread notifications for the home bell (GET notifications/unread-count/).
  Future<int> unreadCount() async {
    final res = await _dio.get<Map<String, dynamic>>(
      'notifications/unread-count/',
    );
    return res.data?['unread_count'] as int? ?? 0;
  }

  Future<void> markRead(int id) async {
    await _dio.post('notifications/$id/read/');
  }

  Future<void> markAnnouncementRead(int id) async {
    await _dio.post('announcements/$id/read/');
  }

  Future<void> registerDevice({
    required String token,
    required String platform,
  }) async {
    await _dio.post(
      'devices/register/',
      data: {'token': token, 'platform': platform},
    );
  }
}

final engagementRepositoryProvider = Provider<EngagementRepository>(
  (ref) => EngagementRepository(ref.watch(dioProvider)),
);

final announcementsProvider =
    FutureProvider.autoDispose<Paginated<Announcement>>((ref) {
      ref.watch(authControllerProvider);
      return ref.watch(engagementRepositoryProvider).announcements();
    });

/// The announcements screen's feed for one filter chip, a page at a time.
class AnnouncementsFeed {
  const AnnouncementsFeed({
    this.items = const [],
    this.page = 0,
    this.hasMore = false,
    this.loadingMore = false,
  });

  final List<Announcement> items;
  final int page;
  final bool hasMore;
  final bool loadingMore;

  bool get hasUnread => items.any((a) => !a.isRead);

  AnnouncementsFeed copyWith({
    List<Announcement>? items,
    int? page,
    bool? hasMore,
    bool? loadingMore,
  }) => AnnouncementsFeed(
    items: items ?? this.items,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
  );
}

class AnnouncementsFeedController extends AsyncNotifier<AnnouncementsFeed> {
  AnnouncementsFeedController(this.audience);

  /// The chip: all | everyone | members | students | centre.
  final String audience;

  @override
  Future<AnnouncementsFeed> build() async {
    ref.watch(authControllerProvider);
    final first = await ref
        .read(engagementRepositoryProvider)
        .announcements(audience: audience);
    return AnnouncementsFeed(
      items: first.results,
      page: 1,
      hasMore: first.next != null,
    );
  }

  Future<void> loadMore() async {
    final current = state.asData?.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final next = await ref
          .read(engagementRepositoryProvider)
          .announcements(audience: audience, page: current.page + 1);
      final seen = {for (final a in current.items) a.id};
      state = AsyncData(
        current.copyWith(
          items: [
            ...current.items,
            ...next.results.where((a) => !seen.contains(a.id)),
          ],
          page: current.page + 1,
          hasMore: next.next != null,
          loadingMore: false,
        ),
      );
    } catch (_) {
      // The loaded pages stay; scrolling again retries.
      state = AsyncData(current.copyWith(loadingMore: false));
    }
  }

  /// Clears one unread dot locally once the server has it.
  void markRead(int id) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        items: [
          for (final a in current.items)
            a.id == id ? a.copyWith(isRead: true) : a,
        ],
      ),
    );
  }

  /// Clears every dot locally (after "Mark all read" succeeds).
  void markAllRead() {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        items: [for (final a in current.items) a.copyWith(isRead: true)],
      ),
    );
  }
}

final announcementsFeedProvider = AsyncNotifierProvider.autoDispose
    .family<AnnouncementsFeedController, AnnouncementsFeed, String>(
      AnnouncementsFeedController.new,
    );


/// The home bell's badge for a signed-in member. A guest has no
/// notifications, and a failed call shows no badge rather than an error:
/// the count is a hint, never a reason to break the header.
final unreadNotificationCountProvider = FutureProvider.autoDispose<int>((
  ref,
) async {
  if (!ref.watch(isLoggedInProvider)) return 0;
  try {
    return await ref.watch(engagementRepositoryProvider).unreadCount();
  } catch (_) {
    return 0;
  }
});

/// The 13.7 switches. Topics decide what is pushed; the inbox keeps
/// everything. Receipts and booking changes are always sent (D-42).
class NotificationPreferences {
  const NotificationPreferences({
    this.announcements = true,
    this.replies = true,
    this.reminders = true,
    this.dailyInspiration = false,
    this.giving = false,
    this.smsBookings = true,
    this.email = false,
    this.quietHoursEnabled = true,
    this.quietStart = '22:00',
    this.quietEnd = '06:00',
  });

  final bool announcements;
  final bool replies;
  final bool reminders;
  final bool dailyInspiration;
  final bool giving;
  final bool smsBookings;
  final bool email;
  final bool quietHoursEnabled;

  /// "HH:MM", in the phone's time zone.
  final String quietStart;
  final String quietEnd;

  /// The server field for each switch.
  static const fields = [
    'announcements',
    'replies',
    'reminders',
    'daily_inspiration',
    'giving',
  ];

  bool topic(String field) => switch (field) {
    'announcements' => announcements,
    'replies' => replies,
    'reminders' => reminders,
    'daily_inspiration' => dailyInspiration,
    'giving' => giving,
    'sms_bookings' => smsBookings,
    'email' => email,
    'quiet_hours_enabled' => quietHoursEnabled,
    _ => false,
  };

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) =>
      NotificationPreferences(
        announcements: json['announcements'] as bool? ?? true,
        replies: json['replies'] as bool? ?? true,
        reminders: json['reminders'] as bool? ?? true,
        dailyInspiration: json['daily_inspiration'] as bool? ?? false,
        giving: json['giving'] as bool? ?? false,
        smsBookings: json['sms_bookings'] as bool? ?? true,
        email: json['email'] as bool? ?? false,
        quietHoursEnabled: json['quiet_hours_enabled'] as bool? ?? true,
        quietStart: json['quiet_start'] as String? ?? '22:00',
        quietEnd: json['quiet_end'] as String? ?? '06:00',
      );

  Map<String, Object> toJson() => {
    'announcements': announcements,
    'replies': replies,
    'reminders': reminders,
    'daily_inspiration': dailyInspiration,
    'giving': giving,
    'sms_bookings': smsBookings,
    'email': email,
    'quiet_hours_enabled': quietHoursEnabled,
    'quiet_start': quietStart,
    'quiet_end': quietEnd,
  };

  /// A copy with [changes] (server field names) applied.
  NotificationPreferences apply(Map<String, Object> changes) =>
      NotificationPreferences.fromJson({...toJson(), ...changes});
}
