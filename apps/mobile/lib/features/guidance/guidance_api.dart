// Guidance requests from the JIVA API (`guidance…`), read into the app's
// models so the screens stay as they are. JIVA's kinds, statuses and
// authors are upper-case; ids are strings. Replies come signed as the
// master's (`MASTER`), never with a staff name.

import 'guidance_models.dart';

DateTime? _date(Object? raw) =>
    DateTime.tryParse(raw as String? ?? '')?.toLocal();

int _int(Object? raw, [int fallback = 0]) =>
    raw is int ? raw : (raw is num ? raw.toInt() : fallback);

String _str(Object? raw) => raw is String ? raw : '';

String? _id(Object? raw) => raw == null ? null : '$raw';

GuidanceOptions guidanceOptionsFromJiva(Map<String, dynamic> json) =>
    GuidanceOptions(
      categories: [
        for (final row in (json['categories'] as List? ?? const []))
          if (row is Map)
            GuidanceCategory(
              id: '${row['id']}',
              name: _str(row['name']),
              description: _str(row['description']),
            ),
      ],
      replyDays: _int(json['reply_days'], 14),
      titleMaxLength: _int(json['title_max_length'], guidanceTitleMaxLength),
      bodyMaxLength: _int(json['body_max_length'], guidanceBodyMaxLength),
    );

GuidanceMessage guidanceMessageFromJiva(Map<String, dynamic> json) {
  final teaching = json['suggested_teaching'];
  return GuidanceMessage(
    id: '${json['id']}',
    fromMember: _str(json['author']).toUpperCase() == 'MEMBER',
    body: _str(json['body']),
    createdAt:
        _date(json['created_at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
    read: json['read'] as bool? ?? false,
    teaching: teaching is Map
        ? SuggestedTeaching(
            slug: _str(teaching['slug']),
            title: _str(teaching['title']),
            durationMinutes: teaching['duration_minutes'] is num
                ? (teaching['duration_minutes'] as num).toInt()
                : null,
          )
        : null,
  );
}

GuidanceRef? _ref(Object? json) {
  if (json is! Map) return null;
  return GuidanceRef(
    id: '${json['id']}',
    reference: _str(json['reference']),
    title: _str(json['title']),
    status: GuidanceStatus.parse(json['status']),
  );
}

/// A list row or a whole request (the detail adds messages and actions).
GuidanceRequest guidanceRequestFromJiva(Map<String, dynamic> json) =>
    GuidanceRequest(
      id: '${json['id']}',
      reference: _str(json['reference']),
      kind: GuidanceKind.parse(json['kind']),
      title: _str(json['title']),
      status: GuidanceStatus.parse(json['status']),
      createdAt:
          _date(json['created_at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      category: _str(json['category']),
      categoryId: _id(json['category_id']),
      updatedAt: _date(json['updated_at']),
      answeredAt: _date(json['answered_at']),
      withMasterAt: _date(json['with_master_at']),
      closedAt: _date(json['closed_at']),
      closedBy: _str(json['closed_by']).toLowerCase(),
      helpful: json['helpful'] as bool?,
      unreadReplies: _int(json['unread_replies']),
      followUpOf: _ref(json['follow_up_of']),
      followUps: [
        for (final row in (json['follow_ups'] as List? ?? const [])) ?_ref(row),
      ],
      messages: [
        for (final row in (json['messages'] as List? ?? const []))
          if (row is Map<String, dynamic>) guidanceMessageFromJiva(row),
      ],
      canAdd: json['can_add'] as bool? ?? false,
      canWithdraw: json['can_withdraw'] as bool? ?? false,
      canClose: json['can_close'] as bool? ?? false,
      canFollowUp: json['can_follow_up'] as bool? ?? false,
      replyDays: _int(json['reply_days'], 14),
    );

/// `GET guidance`: the rows and how many are open.
GuidancePage guidancePageFromJiva(Map<String, dynamic> json) {
  final counts = json['counts'] is Map ? json['counts'] as Map : const {};
  return GuidancePage(
    openCount: _int(counts['open']),
    requests: [
      for (final row in (json['results'] as List? ?? const []))
        if (row is Map<String, dynamic>) guidanceRequestFromJiva(row),
    ],
  );
}
