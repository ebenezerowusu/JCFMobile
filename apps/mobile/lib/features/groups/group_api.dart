// Groups from the JIVA API (`groups…`), read into the app's Group so the
// directory, detail and my-groups screens stay as they are. JIVA's kinds
// and statuses are upper-case; ids are strings.

import 'group_models.dart';

DateTime? _date(Object? raw) =>
    DateTime.tryParse(raw as String? ?? '')?.toLocal();

int? _intOrNull(Object? raw) =>
    raw is int ? raw : (raw is num ? raw.toInt() : null);

String _str(Object? raw) => raw is String ? raw : '';

GroupRequest? _request(Object? json) {
  if (json is! Map) return null;
  return GroupRequest(
    status: GroupStatus.parse(json['status']),
    message: _str(json['message']),
    requestedAt: _date(json['requested_at']),
    decidedAt: _date(json['decided_at']),
    decisionNote: _str(json['decision_note']),
  );
}

/// One JIVA group (a list row or the detail) as the app's [Group].
Group groupFromJiva(Map<String, dynamic> json) {
  final centre = json['centre'];
  final note = json['latest_note'];
  return Group(
    id: '${json['id']}',
    name: _str(json['name']),
    description: _str(json['description']),
    kind: GroupKind.parse(json['kind']),
    image: _str(json['image']),
    centreId: centre is Map && centre['id'] != null ? '${centre['id']}' : null,
    centreName: centre is Map ? _str(centre['name']) : '',
    isOnline: json['is_online'] as bool? ?? false,
    location: _str(json['location']),
    weekday: _intOrNull(json['meeting_weekday']),
    meetingNote: _str(json['meeting_note']),
    nextMeeting: _date(json['next_meeting']),
    nextMeetingEnd: _date(json['next_meeting_end']),
    leaderName: _str(json['leader_name']),
    capacity: _intOrNull(json['capacity']),
    memberCount: _intOrNull(json['member_count']) ?? 0,
    placesLeft: _intOrNull(json['places_left']),
    isFull: json['is_full'] as bool? ?? false,
    status: GroupStatus.parse(json['my_status']),
    request: _request(json['my_request']),
    watching: json['watching'] as bool? ?? false,
    memberSince: _date(json['member_since']),
    whatsappLink: _str(json['whatsapp_link']),
    latestNote: note is Map && _str(note['body']).isNotEmpty
        ? GroupNote(
            body: _str(note['body']),
            authorName: _str(note['author_name']),
            createdAt: _date(note['created_at']) ?? DateTime.now(),
          )
        : null,
    similar: [
      for (final row in (json['similar'] as List? ?? const []))
        if (row is Map<String, dynamic>) groupFromJiva(row),
    ],
  );
}

/// A JIVA list of groups.
List<Group> groupsFromJiva(Object? rows) => [
  for (final row in (rows as List? ?? const []))
    if (row is Map<String, dynamic>) groupFromJiva(row),
];

/// One fellow member. A member who hides their name comes with an empty
/// first name (the screen shows them without one).
GroupMember groupMemberFromJiva(Map<String, dynamic> json) => GroupMember(
  firstName: json['hidden'] == true ? '' : _str(json['first_name']),
  centre: _str(json['centre']),
  isYou: json['is_you'] as bool? ?? false,
);
