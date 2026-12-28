import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_models/jcf_models.dart' show Member;

import '../../core/jiva_errors.dart';
import '../../core/providers.dart';
import '../auth/auth_controller.dart';
import 'group_api.dart';

/// Groups (design 15): staff create groups; joining is always a request a
/// leader approves (D-49, D-50). Signed-in members and students only.

/// The API's limit on the note to the leader (15.5).
const groupNoteMaxLength = 255;

enum GroupKind {
  study,
  service,
  music,
  prayer,
  other;

  static GroupKind parse(Object? raw) => GroupKind.values.firstWhere(
    (k) => raw is String && k.name == raw.toLowerCase(),
    orElse: () => GroupKind.other,
  );
}

/// The caller's own relationship to a group.
enum GroupStatus {
  none,
  pending,
  approved,
  declined;

  static GroupStatus parse(Object? raw) =>
      switch (raw is String ? raw.toLowerCase() : raw) {
        'pending' => GroupStatus.pending,
        'approved' => GroupStatus.approved,
        'declined' => GroupStatus.declined,
        _ => GroupStatus.none,
      };
}

@immutable
class GroupRequest {
  const GroupRequest({
    required this.status,
    this.message = '',
    this.requestedAt,
    this.decidedAt,
    this.decisionNote = '',
  });

  final GroupStatus status;
  final String message;
  final DateTime? requestedAt;
  final DateTime? decidedAt;

  /// The leader's optional message on a declined request (D-51).
  final String decisionNote;
}

@immutable
class GroupNote {
  const GroupNote({
    required this.body,
    this.authorName = '',
    required this.createdAt,
  });

  final String body;
  final String authorName;
  final DateTime createdAt;
}

@immutable
class Group {
  const Group({
    required this.id,
    required this.name,
    this.description = '',
    this.kind = GroupKind.other,
    this.image = '',
    this.centreId,
    this.centreName = '',
    this.isOnline = false,
    this.location = '',
    this.weekday,
    this.meetingNote = '',
    this.nextMeeting,
    this.nextMeetingEnd,
    this.leaderName = '',
    this.capacity,
    this.memberCount = 0,
    this.placesLeft,
    this.isFull = false,
    this.status = GroupStatus.none,
    this.request,
    this.watching = false,
    this.memberSince,
    this.whatsappLink = '',
    this.latestNote,
    this.similar = const [],
  });

  final String id;
  final String name;
  final String description;
  final GroupKind kind;
  final String image;
  final String? centreId;
  final String centreName;
  final bool isOnline;

  /// The room or place, e.g. "Library room".
  final String location;

  /// ISO weekday (1 Monday … 7 Sunday), in the centre's zone.
  final int? weekday;

  /// Instead of a weekly day, e.g. "First Saturday".
  final String meetingNote;

  /// The next weekly meeting, in the phone's time (D-270).
  final DateTime? nextMeeting;
  final DateTime? nextMeetingEnd;
  final String leaderName;
  final int? capacity;
  final int memberCount;
  final int? placesLeft;
  final bool isFull;
  final GroupStatus status;
  final GroupRequest? request;

  /// "Tell me when a place opens" is on (D-54).
  final bool watching;

  // Detail only.
  final DateTime? memberSince;

  /// Members only (D-53).
  final String whatsappLink;
  final GroupNote? latestNote;
  final List<Group> similar;

  bool get isMember => status == GroupStatus.approved;

  /// Full, and the caller is not in it.
  bool get closedToMe => isFull && !isMember;

  /// Meets on Saturday or Sunday.
  bool get meetsWeekend => weekday == 6 || weekday == 7;

  Group copyWith({
    GroupStatus? status,
    GroupRequest? request,
    bool clearRequest = false,
    bool? watching,
    int? memberCount,
    int? placesLeft,
    bool? isFull,
  }) => Group(
    id: id,
    name: name,
    description: description,
    kind: kind,
    image: image,
    centreId: centreId,
    centreName: centreName,
    isOnline: isOnline,
    location: location,
    weekday: weekday,
    meetingNote: meetingNote,
    nextMeeting: nextMeeting,
    nextMeetingEnd: nextMeetingEnd,
    leaderName: leaderName,
    capacity: capacity,
    memberCount: memberCount ?? this.memberCount,
    placesLeft: placesLeft ?? this.placesLeft,
    isFull: isFull ?? this.isFull,
    status: status ?? this.status,
    request: clearRequest ? null : (request ?? this.request),
    watching: watching ?? this.watching,
    memberSince: memberSince,
    whatsappLink: whatsappLink,
    latestNote: latestNote,
    similar: similar,
  );
}

@immutable
class GroupMember {
  const GroupMember({
    required this.firstName,
    this.centre = '',
    this.isYou = false,
  });

  final String firstName;
  final String centre;
  final bool isYou;
}

@immutable
class MyGroups {
  const MyGroups({this.groups = const [], this.requests = const []});

  /// Groups I belong to.
  final List<Group> groups;

  /// Requests waiting or declined.
  final List<Group> requests;

  int get waiting =>
      requests.where((g) => g.status == GroupStatus.pending).length;
}

/// When a group meets, for the filters (15.2).
enum GroupMeets { weekdays, weekends }

/// The directory's filters (15.1, 15.2), applied on the device so the
/// sheet can say how many groups it will show.
@immutable
class GroupFilters {
  const GroupFilters({
    this.kind,
    this.query = '',
    this.centre,
    this.online = false,
    this.meets,
    this.withPlaces = false,
  });

  final GroupKind? kind;
  final String query;

  /// A centre name, or null for any.
  final String? centre;

  /// Only groups that meet online.
  final bool online;
  final GroupMeets? meets;
  final bool withPlaces;

  bool get hasSheetFilters =>
      centre != null || online || meets != null || withPlaces;

  GroupFilters copyWith({
    GroupKind? kind,
    bool clearKind = false,
    String? query,
    String? centre,
    bool clearCentre = false,
    bool? online,
    GroupMeets? meets,
    bool clearMeets = false,
    bool? withPlaces,
  }) => GroupFilters(
    kind: clearKind ? null : (kind ?? this.kind),
    query: query ?? this.query,
    centre: clearCentre ? null : (centre ?? this.centre),
    online: online ?? this.online,
    meets: clearMeets ? null : (meets ?? this.meets),
    withPlaces: withPlaces ?? this.withPlaces,
  );

  bool matches(Group g) {
    if (kind != null && g.kind != kind) return false;
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty &&
        !g.name.toLowerCase().contains(q) &&
        !g.centreName.toLowerCase().contains(q)) {
      return false;
    }
    if (centre != null && g.centreName != centre) return false;
    if (online && !g.isOnline) return false;
    if (meets == GroupMeets.weekends && !g.meetsWeekend) return false;
    if (meets == GroupMeets.weekdays && (g.weekday == null || g.meetsWeekend)) {
      return false;
    }
    if (withPlaces && g.isFull) return false;
    return true;
  }

  List<Group> apply(List<Group> groups) => groups.where(matches).toList();
}

class GroupRejected implements Exception {
  const GroupRejected(this.code, [this.message = '']);

  final String code;
  final String message;
}

class GroupNotFound implements Exception {
  const GroupNotFound();
}

// ---------------------------------------------------------------------------
// Repository
// ---------------------------------------------------------------------------

class GroupsRepository {
  GroupsRepository(this._dio);

  final Dio _dio;

  Future<List<Group>> list() async {
    final res = await _dio.get<List<dynamic>>('groups');
    return groupsFromJiva(res.data);
  }

  Future<MyGroups> mine() async {
    final res = await _dio.get<Map<String, dynamic>>('groups/mine');
    return MyGroups(
      groups: groupsFromJiva(res.data?['groups']),
      requests: groupsFromJiva(res.data?['requests']),
    );
  }

  Future<Group> detail(String id) =>
      _call(() => _dio.get<Map<String, dynamic>>('groups/$id'));

  Future<Group> join(String id, {String message = ''}) => _call(
    () => _dio.post<Map<String, dynamic>>(
      'groups/$id/join',
      data: {'message': message.trim()},
    ),
  );

  Future<Group> withdraw(String id) =>
      _call(() => _dio.delete<Map<String, dynamic>>('groups/$id/join'));

  Future<Group> leave(String id) =>
      _call(() => _dio.post<Map<String, dynamic>>('groups/$id/leave'));

  Future<Group> watch(String id, {required bool on}) => _call(
    () => on
        ? _dio.put<Map<String, dynamic>>('groups/$id/watch')
        : _dio.delete<Map<String, dynamic>>('groups/$id/watch'),
  );

  Future<List<GroupMember>> members(String id) async {
    try {
      final res = await _dio.get<List<dynamic>>('groups/$id/members');
      return [
        for (final row in (res.data ?? const []))
          if (row is Map<String, dynamic>) groupMemberFromJiva(row),
      ];
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) throw const GroupNotFound();
      rethrow;
    }
  }

  Future<Group> _call(
    Future<Response<Map<String, dynamic>>> Function() send,
  ) async {
    try {
      final res = await send();
      return groupFromJiva(res.data!);
    } on DioException catch (error) {
      final code = error.response?.statusCode;
      if (code == 404) throw const GroupNotFound();
      if (code != null && code >= 400 && code < 500) {
        final (reason, message) = jivaRefusal(error.response?.data);
        throw GroupRejected(reason, message);
      }
      rethrow;
    }
  }
}

final groupsRepositoryProvider = Provider<GroupsRepository>(
  (ref) => GroupsRepository(ref.watch(dioProvider)),
);

/// The signed-in person, for first names and the centre (16.5, 17.4).
/// Its own provider so tests set it without the auth machinery.
final communityMemberProvider = Provider<Member?>(
  (ref) => ref.watch(authControllerProvider).asData?.value,
);

final groupsListProvider = FutureProvider.autoDispose<List<Group>>((ref) {
  if (!ref.watch(isLoggedInProvider)) return const [];
  return ref.watch(groupsRepositoryProvider).list();
});

final myGroupsProvider = FutureProvider.autoDispose<MyGroups>((ref) {
  if (!ref.watch(isLoggedInProvider)) return const MyGroups();
  return ref.watch(groupsRepositoryProvider).mine();
});

final groupDetailProvider = FutureProvider.autoDispose.family<Group, String>(
  (ref, id) => ref.watch(groupsRepositoryProvider).detail(id),
);

final groupMembersProvider = FutureProvider.autoDispose
    .family<List<GroupMember>, String>(
      (ref, id) => ref.watch(groupsRepositoryProvider).members(id),
    );
