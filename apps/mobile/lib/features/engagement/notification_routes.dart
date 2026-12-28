import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where a notification leads (design 13.3: "Tapping a notification opens
/// the thing it's about"), for an inbox row and a push tap alike.
///
/// The server sends a typed `data` payload (`type` plus ids; see JCFAdmin's
/// engagement/notify.py, D-271; JIVA's apps/engagement/notify.py). It also sends a `route`, which is ignored
/// here on purpose: like the splash's `initial_route`, a path from the
/// network is data, never an instruction. The destination is rebuilt from
/// the type and validated ids, so a payload can only ever reach one of the
/// screens listed below. Anything else returns null, and the inbox opens
/// its own detail screen (13.4) instead.

/// The notification types the app knows, and the screen each opens.
/// `message` has no screen of its own (null route). Sections 15–17 added
/// `group` → the group, `volunteer_shift`, `volunteer_hours` and
/// `testimony` (D-288). Section 18 added `donation_receipt` → the gift's
/// receipt, `monthly_gift_charged` → the gift and `monthly_gift_failed` →
/// Manage monthly partnership (D-298). Section 19 added the shop's
/// `order_paid`, `order_ready_for_pickup`, `order_delivered` and
/// `order_refund` → the order, and `order_out_for_delivery` → its
/// tracking (D-307). Section 20 added `profile_change_approved` and
/// `profile_change_declined` → Profile changes, and
/// `membership_number_issued` → the membership card (D-320). Sections
/// 21–22 added `data_export_ready` and `account_deletion_update` → Data and
/// privacy, and `problem_report_reply` → Your reports (D-331). JIVA added
/// `event_reminder` → the event; announcement and event ids are UUIDs
/// (D-360).
const notificationTypes = <String>{
  'announcement',
  'event_reminder',
  'centre_update',
  'level_open',
  'certificate_issued',
  'program_registration_confirmed',
  'program_payment',
  'program_waitlist',
  'consultation',
  'guidance',
  'session_question',
  'group',
  'volunteer_shift',
  'volunteer_hours',
  'testimony',
  'donation_receipt',
  'monthly_gift_charged',
  'monthly_gift_failed',
  'order_paid',
  'order_ready_for_pickup',
  'order_out_for_delivery',
  'order_delivered',
  'order_refund',
  'profile_change_approved',
  'profile_change_declined',
  'membership_number_issued',
  'data_export_ready',
  'account_deletion_update',
  'problem_report_reply',
  'message',
};

final _jivaId = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  caseSensitive: false,
);

/// Whether [value] is a JIVA id (a UUID), the only ids announcements,
/// notifications and events have.
bool isJivaId(Object? value) => value is String && _jivaId.hasMatch(value);

final _slug = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');
final _reference = RegExp(r'^[A-Za-z0-9][A-Za-z0-9-]{2,39}$');
final _certificate = RegExp(r'^JCF-C-\d{4}-\d{4,8}$');
final _shopOrder = RegExp(r'^JCF-SHOP-\d{4}-\d{4,6}$');
// A JIVA record id (UUID), or an old numeric one.
final _recordId = RegExp(
  r'^(\d{1,10}|[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})$',
);

/// A positive id from an int or a numeric string (FCM sends strings).
int? _id(Object? value) {
  final id = value is int
      ? value
      : value is String && RegExp(r'^\d{1,10}$').hasMatch(value)
      ? int.parse(value)
      : null;
  return id != null && id > 0 ? id : null;
}

final _uuid = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

/// A JIVA id (a UUID) or, from the old API, a positive number.
String? _key(Object? value) =>
    _id(value)?.toString() ?? _match(value, _uuid, max: 36);

String? _match(Object? value, RegExp pattern, {int max = 120}) =>
    value is String && value.length <= max && pattern.hasMatch(value)
    ? value
    : null;

/// The app route for a notification's [data], or null when it has none
/// (or the payload is unknown or malformed).
String? routeForNotificationData(Map<String, dynamic>? data) {
  if (data == null) return null;
  final type = data['type'];
  String? withId(String key, String Function(int) build) {
    final id = _id(data[key]);
    return id == null ? null : build(id);
  }

  String? withJivaId(String key, String Function(String) build) {
    final id = data[key];
    return isJivaId(id) ? build(id as String) : null;
  }

  String? withKey(String key, String Function(String) build) {
    final id = _key(data[key]);
    return id == null ? null : build(id);
  }

  switch (type) {
    case 'announcement':
      return withJivaId('id', (id) => '/announcements/$id');
    case 'event_reminder':
      return withJivaId('event_id', (id) => '/activities/$id');
    case 'centre_update':
      return withJivaId('centre_id', (id) => '/centres/$id') ??
          withId('centre_id', (id) => '/centres/$id');
    case 'level_open':
      return withId('module_id', (id) => '/practice/journey/levels/$id');
    case 'certificate_issued':
      final code = _match(data['code'], _certificate, max: 24);
      return code == null ? null : '/practice/certificates/$code';
    case 'program_registration_confirmed':
      final ref = _match(data['reference'], _reference, max: 40);
      return ref == null ? null : '/programs/registrations/$ref';
    case 'program_payment':
      final ref = _match(data['reference'], _reference, max: 40);
      return ref == null ? null : '/programs/registrations/$ref/receipt';
    case 'program_waitlist':
      final slug = _match(data['program_slug'], _slug);
      return slug == null ? null : '/programs/$slug';
    case 'consultation':
      final id = _match('${data['id'] ?? ''}', _recordId, max: 36);
      return id == null ? null : '/consultations/$id';
    case 'guidance':
      return withKey('id', (id) => '/guidance/$id');
    case 'session_question':
      return withId('id', (id) => '/sessions/questions/$id');
    case 'group':
      return withKey('group_id', (id) => '/groups/$id');
    case 'volunteer_shift':
      return withKey('signup_id', (id) => '/volunteer/shifts/$id');
    case 'volunteer_hours':
      return '/volunteer/hours';
    case 'testimony':
      return withKey('id', (id) => '/testimonies/mine/$id');
    case 'donation_receipt':
      return withId('donation_id', (id) => '/give/mine/gifts/$id/receipt');
    case 'monthly_gift_charged':
      return withId('donation_id', (id) => '/give/mine/gifts/$id');
    case 'monthly_gift_failed':
      return '/give/monthly/manage';
    case 'order_paid' ||
        'order_ready_for_pickup' ||
        'order_delivered' ||
        'order_refund':
      final ref = _match(data['reference'], _shopOrder, max: 24);
      return ref == null ? null : '/shop/orders/$ref';
    case 'order_out_for_delivery':
      final ref = _match(data['reference'], _shopOrder, max: 24);
      return ref == null ? null : '/shop/orders/$ref/track';
    case 'profile_change_approved' || 'profile_change_declined':
      return '/profile/changes';
    case 'membership_number_issued':
      return '/profile/card';
    case 'data_export_ready' || 'account_deletion_update':
      return '/settings/privacy';
    case 'problem_report_reply':
      return withId('report_id', (_) => '/settings/help/reports');
    default:
      // 'message', and every unknown type: no screen to open.
      return null;
  }
}

/// A local notification carrying a server payload has this prefix, then
/// the JSON `data` (so the alarm scheduler's single tap handler can route
/// it alongside practice and event reminders).
const notificationPayloadPrefix = 'notification:';

/// The `data` inside a [notificationPayloadPrefix] payload, else null.
Map<String, dynamic>? notificationDataFromPayload(String? payload) {
  if (payload == null || !payload.startsWith(notificationPayloadPrefix)) {
    return null;
  }
  try {
    final decoded = jsonDecode(
      payload.substring(notificationPayloadPrefix.length),
    );
    return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
  } catch (_) {
    return null;
  }
}

/// Where push taps come from: the app's push provider, once there is one.
///
/// A seam, like `PushTokenProvider`: the project has no Firebase yet, so
/// [NoPushNotificationTapSource] reports no taps. When FCM lands, an
/// implementation maps `FirebaseMessaging.onMessageOpenedApp` to [taps]
/// and `getInitialMessage()` to [initialTap], and nothing else changes.
abstract interface class NotificationTapSource {
  /// Taps while the app is running (or resumed from the background).
  Stream<Map<String, dynamic>> get taps;

  /// The tap that launched the app from cold, if any. Consumed once.
  Future<Map<String, dynamic>?> initialTap();
}

class NoPushNotificationTapSource implements NotificationTapSource {
  const NoPushNotificationTapSource();

  @override
  Stream<Map<String, dynamic>> get taps => const Stream.empty();

  @override
  Future<Map<String, dynamic>?> initialTap() async => null;
}

final notificationTapSourceProvider = Provider<NotificationTapSource>(
  (ref) => const NoPushNotificationTapSource(),
);

/// Turns push taps into navigation: the cold-start tap first, then each
/// later tap. A payload with no route opens the inbox, so a tap always
/// lands somewhere sensible.
class NotificationTapRouter {
  NotificationTapRouter(this._source, this._navigate);

  final NotificationTapSource _source;
  final void Function(String route) _navigate;
  StreamSubscription<Map<String, dynamic>>? _subscription;

  /// The route a tapped payload opens.
  @visibleForTesting
  static String routeForTap(Map<String, dynamic> data) =>
      routeForNotificationData(data) ?? '/notifications';

  Future<void> start() async {
    _subscription ??= _source.taps.listen(
      (data) => _navigate(routeForTap(data)),
      onError: (Object _) {},
    );
    try {
      final initial = await _source.initialTap();
      if (initial != null) _navigate(routeForTap(initial));
    } catch (_) {
      // A failed launch lookup costs only that one deep link.
    }
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}
