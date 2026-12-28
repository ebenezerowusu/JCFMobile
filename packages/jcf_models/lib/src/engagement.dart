/// A foundation announcement.
class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.audience,
    this.summary = '',
    this.centreName = '',
    this.imageUrl = '',
    this.pinned = false,
    this.pinnedUntil,
    this.isRead = true,
    this.createdAt,
  });

  /// A JIVA id (a UUID).
  final String id;
  final String title;
  final String body;
  final String audience;

  /// The one-line list summary: authored, or the server's trimmed body.
  final String summary;

  /// The centre an announcement is limited to (D-98); empty for everyone
  /// in its audience.
  final String centreName;
  final String imageUrl;
  final bool pinned;

  /// When the pin drops off by itself (D-40); null while pinned with no
  /// end date, or not pinned.
  final String? pinnedUntil;
  final bool isRead;
  final String? createdAt;

  factory Announcement.fromJson(Map<String, dynamic> json) => Announcement(
        id: '${json['id'] ?? ''}',
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        audience: json['audience'] as String? ?? 'public',
        summary: json['summary'] as String? ?? '',
        centreName: json['centre_name'] as String? ?? '',
        imageUrl: json['image_url'] as String? ?? '',
        pinned: json['pinned'] as bool? ?? false,
        pinnedUntil: json['pinned_until'] as String?,
        isRead: json['is_read'] as bool? ?? true,
        createdAt: json['created_at'] as String?,
      );

  /// The list line: the summary, falling back to the body.
  String get listSummary => summary.isNotEmpty ? summary : body;

  Announcement copyWith({bool? isRead}) => Announcement(
        id: id,
        title: title,
        body: body,
        audience: audience,
        summary: summary,
        centreName: centreName,
        imageUrl: imageUrl,
        pinned: pinned,
        pinnedUntil: pinnedUntil,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt,
      );
}

/// An in-app notification.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.isRead,
    this.createdAt,
    this.data = const {},
  });

  /// A JIVA id (a UUID).
  final String id;
  final String title;
  final String body;
  final bool isRead;
  final String? createdAt;

  /// The typed payload (`type`, ids, `route`; see the backend's
  /// engagement/notify.py). Data from the network: the app rebuilds any
  /// destination from it and never navigates to `route` as given.
  final Map<String, dynamic> data;

  /// `data['type']`, or '' when there is none.
  String get type => data['type'] is String ? data['type'] as String : '';

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: '${json['id'] ?? ''}',
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        isRead: json['is_read'] as bool? ?? false,
        createdAt: json['created_at'] as String?,
        data: json['data'] is Map
            ? Map<String, dynamic>.from(json['data'] as Map)
            : const {},
      );

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        title: title,
        body: body,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt,
        data: data,
      );
}

/// A consultation/appointment.
class Appointment {
  const Appointment({
    required this.id,
    required this.mode,
    required this.scheduledDate,
    required this.status,
    this.note = '',
  });

  final int id;
  final String mode; // Remote | Onsite
  final String scheduledDate;
  final String status; // requested | confirmed | completed | cancelled
  final String note;

  factory Appointment.fromJson(Map<String, dynamic> json) => Appointment(
        id: json['id'] as int,
        mode: json['mode'] as String? ?? '',
        scheduledDate: json['scheduled_date'] as String? ?? '',
        status: json['status'] as String? ?? 'requested',
        note: json['note'] as String? ?? '',
      );
}
