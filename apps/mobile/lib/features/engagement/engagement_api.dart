// Announcements and the inbox from the JIVA API (`announcements`,
// `notifications`), read into the app's models so the screens stay as they
// are.
//
// JIVA pages by offset (`items`, `count`, `next_offset`); the app's
// controllers count pages, so a page number becomes an offset here. Ids are
// JIVA's UUIDs. An announcement's `image` is the app's `image_url`, its
// `centre` an object, its `published_at` the app's date.

import 'package:jcf_models/jcf_models.dart';

/// How many rows one page asks for.
const engagementPageSize = 20;

/// The offset of a 1-based [page].
int offsetOfPage(int page) => (page < 1 ? 0 : page - 1) * engagementPageSize;

/// A JIVA page (`items`, `count`, `next_offset`) as the app's [Paginated].
Paginated<T> pageFromJiva<T>(
  Map<String, dynamic> json,
  T Function(Map<String, dynamic>) item,
) {
  final next = json['next_offset'];
  return Paginated(
    count: json['count'] as int? ?? 0,
    results: [
      for (final row in (json['items'] as List? ?? const []))
        item(row as Map<String, dynamic>),
    ],
    next: next == null ? null : '$next',
  );
}

/// One JIVA announcement (`AnnouncementOut`).
Announcement announcementFromJiva(Map<String, dynamic> json) {
  final centre = json['centre'] as Map<String, dynamic>?;
  return Announcement(
    id: '${json['id'] ?? ''}',
    title: json['title'] as String? ?? '',
    body: json['body'] as String? ?? '',
    audience: json['audience'] as String? ?? 'public',
    summary: json['summary'] as String? ?? '',
    centreName: centre?['name'] as String? ?? '',
    imageUrl: json['image'] as String? ?? '',
    pinned: json['pinned'] as bool? ?? false,
    pinnedUntil: json['pinned_until'] as String?,
    isRead: json['is_read'] as bool? ?? true,
    createdAt: json['published_at'] as String?,
  );
}

/// One inbox entry (`NotificationOut`); the shape is the app's own.
AppNotification notificationFromJiva(Map<String, dynamic> json) =>
    AppNotification.fromJson(json);
