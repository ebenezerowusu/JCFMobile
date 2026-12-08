import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers.dart';
import '../auth/auth_controller.dart';

/// Guidance requests (design 12): a private letter to the master for
/// guidance or prayer; the reply comes back in the app. Only the member
/// and the guidance team can read a thread (D-33, D-266); notifications
/// only say that a reply arrived. Message bodies are never logged.

const guidanceTitleMaxLength = 120;
const guidanceBodyMaxLength = 3000;

enum GuidanceKind {
  guidance,
  prayer;

  static GuidanceKind parse(Object? raw) =>
      raw == 'prayer' ? GuidanceKind.prayer : GuidanceKind.guidance;
}

enum GuidanceStatus {
  sent,
  withMaster,
  answered,
  closed,
  withdrawn;

  static GuidanceStatus parse(Object? raw) => switch (raw) {
    'with_master' => GuidanceStatus.withMaster,
    'answered' => GuidanceStatus.answered,
    'closed' => GuidanceStatus.closed,
    'withdrawn' => GuidanceStatus.withdrawn,
    _ => GuidanceStatus.sent,
  };

  bool get open => this == sent || this == withMaster;
}

/// The list tabs (12.8).
enum GuidanceFilter {
  open,
  answered,
  closed;

  String get wire => name;
}

DateTime? _date(Object? raw) =>
    DateTime.tryParse(raw as String? ?? '')?.toLocal();

int _int(Object? raw) => raw is int ? raw : (raw is num ? raw.toInt() : 0);

@immutable
class GuidanceCategory {
  const GuidanceCategory({
    required this.id,
    required this.name,
    this.description = '',
  });

  final int id;
  final String name;
  final String description;
}

@immutable
class GuidanceOptions {
  const GuidanceOptions({
    this.categories = const [],
    this.replyDays = 14,
    this.titleMaxLength = guidanceTitleMaxLength,
    this.bodyMaxLength = guidanceBodyMaxLength,
  });

  final List<GuidanceCategory> categories;
  final int replyDays;
  final int titleMaxLength;
  final int bodyMaxLength;

  factory GuidanceOptions.fromJson(Map<String, dynamic> json) =>
      GuidanceOptions(
        categories: [
          for (final row in (json['categories'] as List? ?? const []))
            if (row is Map)
              GuidanceCategory(
                id: _int(row['id']),
                name: row['name'] as String? ?? '',
                description: row['description'] as String? ?? '',
              ),
        ],
        replyDays: _int(json['reply_days'] ?? 14),
        titleMaxLength: _int(
          json['title_max_length'] ?? guidanceTitleMaxLength,
        ),
        bodyMaxLength: _int(json['body_max_length'] ?? guidanceBodyMaxLength),
      );
}

@immutable
class SuggestedTeaching {
  const SuggestedTeaching({
    required this.slug,
    required this.title,
    this.durationMinutes,
  });

  final String slug;
  final String title;
  final int? durationMinutes;
}

@immutable
class GuidanceMessage {
  const GuidanceMessage({
    required this.id,
    required this.fromMember,
    required this.body,
    required this.createdAt,
    this.read = false,
    this.teaching,
  });

  final int id;

  /// The member's own words; otherwise the master's reply (D-35).
  final bool fromMember;
  final String body;
  final DateTime createdAt;

  /// Read by the other side.
  final bool read;
  final SuggestedTeaching? teaching;

  GuidanceMessage asRead() => GuidanceMessage(
    id: id,
    fromMember: fromMember,
    body: body,
    createdAt: createdAt,
    read: true,
    teaching: teaching,
  );

  factory GuidanceMessage.fromJson(Map<String, dynamic> json) {
    final teaching = json['suggested_teaching'] as Map<String, dynamic>?;
    return GuidanceMessage(
      id: _int(json['id']),
      fromMember: json['author'] == 'member',
      body: json['body'] as String? ?? '',
      createdAt:
          _date(json['created_at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      read: json['read'] as bool? ?? false,
      teaching: teaching == null
          ? null
          : SuggestedTeaching(
              slug: teaching['slug'] as String? ?? '',
              title: teaching['title'] as String? ?? '',
              durationMinutes: teaching['duration_minutes'] as int?,
            ),
    );
  }
}

@immutable
class GuidanceRef {
  const GuidanceRef({
    required this.id,
    required this.reference,
    required this.title,
    required this.status,
  });

  final int id;
  final String reference;
  final String title;
  final GuidanceStatus status;

  static GuidanceRef? fromJson(Object? json) {
    if (json is! Map) return null;
    return GuidanceRef(
      id: _int(json['id']),
      reference: json['reference'] as String? ?? '',
      title: json['title'] as String? ?? '',
      status: GuidanceStatus.parse(json['status']),
    );
  }
}

@immutable
class GuidanceRequest {
  const GuidanceRequest({
    required this.id,
    required this.reference,
    required this.kind,
    required this.title,
    required this.status,
    required this.createdAt,
    this.category = '',
    this.categoryId,
    this.updatedAt,
    this.answeredAt,
    this.withMasterAt,
    this.closedAt,
    this.closedBy = '',
    this.helpful,
    this.unreadReplies = 0,
    this.followUpOf,
    this.followUps = const [],
    this.messages = const [],
    this.canAdd = false,
    this.canWithdraw = false,
    this.canClose = false,
    this.canFollowUp = false,
    this.replyDays = 14,
  });

  final int id;
  final String reference;
  final GuidanceKind kind;
  final String title;
  final GuidanceStatus status;
  final DateTime createdAt;
  final String category;
  final int? categoryId;
  final DateTime? updatedAt;
  final DateTime? answeredAt;
  final DateTime? withMasterAt;
  final DateTime? closedAt;
  final String closedBy;
  final bool? helpful;
  final int unreadReplies;
  final GuidanceRef? followUpOf;
  final List<GuidanceRef> followUps;
  final List<GuidanceMessage> messages;
  final bool canAdd;
  final bool canWithdraw;
  final bool canClose;
  final bool canFollowUp;
  final int replyDays;

  /// The member's first letter.
  GuidanceMessage? get letter =>
      messages.where((m) => m.fromMember).firstOrNull;

  List<GuidanceMessage> get replies => [
    for (final m in messages)
      if (!m.fromMember) m,
  ];

  /// Everything the member added after the first letter.
  List<GuidanceMessage> get additions => [
    for (final m in messages.skip(1))
      if (m.fromMember) m,
  ];

  /// The replies marked read here, once the server has it.
  GuidanceRequest asRead() => GuidanceRequest(
    id: id,
    reference: reference,
    kind: kind,
    title: title,
    status: status,
    createdAt: createdAt,
    category: category,
    categoryId: categoryId,
    updatedAt: updatedAt,
    answeredAt: answeredAt,
    withMasterAt: withMasterAt,
    closedAt: closedAt,
    closedBy: closedBy,
    helpful: helpful,
    followUpOf: followUpOf,
    followUps: followUps,
    messages: [for (final m in messages) m.fromMember ? m : m.asRead()],
    canAdd: canAdd,
    canWithdraw: canWithdraw,
    canClose: canClose,
    canFollowUp: canFollowUp,
    replyDays: replyDays,
  );

  factory GuidanceRequest.fromJson(Map<String, dynamic> json) =>
      GuidanceRequest(
        id: _int(json['id']),
        reference: json['reference'] as String? ?? '',
        kind: GuidanceKind.parse(json['kind']),
        title: json['title'] as String? ?? '',
        status: GuidanceStatus.parse(json['status']),
        createdAt:
            _date(json['created_at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
        category: json['category'] as String? ?? '',
        categoryId: json['category_id'] as int?,
        updatedAt: _date(json['updated_at']),
        answeredAt: _date(json['answered_at']),
        withMasterAt: _date(json['with_master_at']),
        closedAt: _date(json['closed_at']),
        closedBy: json['closed_by'] as String? ?? '',
        helpful: json['helpful'] as bool?,
        unreadReplies: _int(json['unread_replies']),
        followUpOf: GuidanceRef.fromJson(json['follow_up_of']),
        followUps: [
          for (final row in (json['follow_ups'] as List? ?? const []))
            ?GuidanceRef.fromJson(row),
        ],
        messages: [
          for (final row in (json['messages'] as List? ?? const []))
            if (row is Map<String, dynamic>) GuidanceMessage.fromJson(row),
        ],
        canAdd: json['can_add'] as bool? ?? false,
        canWithdraw: json['can_withdraw'] as bool? ?? false,
        canClose: json['can_close'] as bool? ?? false,
        canFollowUp: json['can_follow_up'] as bool? ?? false,
        replyDays: _int(json['reply_days'] ?? 14),
      );
}

@immutable
class GuidancePage {
  const GuidancePage({required this.requests, this.openCount = 0});

  final List<GuidanceRequest> requests;
  final int openCount;
}

/// A request in the making (12.2–12.6).
@immutable
class GuidanceDraft {
  const GuidanceDraft({
    this.kind,
    this.categoryId,
    this.title = '',
    this.body = '',
    this.followUpOf,
  });

  final GuidanceKind? kind;
  final int? categoryId;
  final String title;
  final String body;
  final int? followUpOf;

  bool get isEmpty => title.trim().isEmpty && body.trim().isEmpty;

  GuidanceDraft copyWith({
    GuidanceKind? kind,
    int? categoryId,
    String? title,
    String? body,
  }) => GuidanceDraft(
    kind: kind ?? this.kind,
    categoryId: categoryId ?? this.categoryId,
    title: title ?? this.title,
    body: body ?? this.body,
    followUpOf: followUpOf,
  );

  Map<String, dynamic> toJson() => {
    'kind': kind?.name,
    'category_id': categoryId,
    'title': title,
    'body': body,
    'follow_up_of': followUpOf,
  };

  static GuidanceDraft? fromJson(Object? json) {
    if (json is! Map) return null;
    return GuidanceDraft(
      kind: json['kind'] == null ? null : GuidanceKind.parse(json['kind']),
      categoryId: json['category_id'] as int?,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      followUpOf: json['follow_up_of'] as int?,
    );
  }
}

class GuidanceRejected implements Exception {
  const GuidanceRejected(this.code, [this.message = '']);

  final String code;
  final String message;
}

class GuidanceNotFound implements Exception {
  const GuidanceNotFound();
}

// ---------------------------------------------------------------------------
// Draft (D-268): kept on this device while writing, so closing the app
// loses nothing; cleared on send and at sign-out.
// ---------------------------------------------------------------------------

abstract class GuidanceDraftStore {
  Future<GuidanceDraft?> read();
  Future<void> write(GuidanceDraft draft);
  Future<void> clear();
}

class PrefsGuidanceDraftStore implements GuidanceDraftStore {
  static const _key = 'guidance_draft.v1';

  @override
  Future<GuidanceDraft?> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      return raw == null ? null : GuidanceDraft.fromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(GuidanceDraft draft) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(draft.toJson()));
    } catch (_) {}
  }

  @override
  Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (_) {}
  }
}

final guidanceDraftStoreProvider = Provider<GuidanceDraftStore>(
  (ref) => PrefsGuidanceDraftStore(),
);

// ---------------------------------------------------------------------------
// Repository
// ---------------------------------------------------------------------------

class GuidanceRepository {
  GuidanceRepository(this._dio);

  final Dio _dio;

  Future<GuidanceOptions> options() async {
    final res = await _dio.get<Map<String, dynamic>>('guidance/options/');
    return GuidanceOptions.fromJson(res.data!);
  }

  Future<GuidancePage> list({GuidanceFilter? filter}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'guidance/',
      queryParameters: {'status': ?filter?.wire},
    );
    final counts = res.data?['counts'] as Map<String, dynamic>? ?? const {};
    return GuidancePage(
      openCount: _int(counts['open']),
      requests: [
        for (final row in (res.data?['results'] as List? ?? const []))
          GuidanceRequest.fromJson(row as Map<String, dynamic>),
      ],
    );
  }

  Future<GuidanceRequest> detail(int id) =>
      _call(() => _dio.get<Map<String, dynamic>>('guidance/$id/'));

  Future<GuidanceRequest> send(GuidanceDraft draft) => _call(
    () => _dio.post<Map<String, dynamic>>(
      'guidance/',
      data: {
        'kind': (draft.kind ?? GuidanceKind.guidance).name,
        'category_id': ?draft.categoryId,
        'title': draft.title.trim(),
        'body': draft.body.trim(),
        'follow_up_of': ?draft.followUpOf,
      },
    ),
  );

  Future<void> markRead(int id) async {
    await _dio.post<void>('guidance/$id/read/');
  }

  Future<GuidanceRequest> add(int id, String body) => _call(
    () => _dio.post<Map<String, dynamic>>(
      'guidance/$id/messages/',
      data: {'body': body.trim()},
    ),
  );

  Future<GuidanceRequest> withdraw(int id) =>
      _call(() => _dio.post<Map<String, dynamic>>('guidance/$id/withdraw/'));

  Future<GuidanceRequest> close(int id, {bool? helpful}) => _call(
    () => _dio.post<Map<String, dynamic>>(
      'guidance/$id/close/',
      data: {'helpful': ?helpful},
    ),
  );

  Future<GuidanceRequest> setHelpful(int id, bool helpful) => _call(
    () => _dio.post<Map<String, dynamic>>(
      'guidance/$id/helpful/',
      data: {'helpful': helpful},
    ),
  );

  Future<GuidanceRequest> _call(
    Future<Response<Map<String, dynamic>>> Function() send,
  ) async {
    try {
      final res = await send();
      return GuidanceRequest.fromJson(res.data!);
    } on DioException catch (error) {
      final code = error.response?.statusCode;
      final data = error.response?.data;
      if (code == 404) throw const GuidanceNotFound();
      if (code != null && code >= 400 && code < 500 && data is Map) {
        throw GuidanceRejected(
          data['code'] as String? ?? 'rejected',
          data['detail'] as String? ?? '',
        );
      }
      rethrow;
    }
  }
}

final guidanceRepositoryProvider = Provider<GuidanceRepository>(
  (ref) => GuidanceRepository(ref.watch(dioProvider)),
);

final guidanceOptionsProvider = FutureProvider.autoDispose<GuidanceOptions>(
  (ref) => ref.watch(guidanceRepositoryProvider).options(),
);

/// All requests (null) or one tab. Empty for a guest.
final guidanceListProvider = FutureProvider.autoDispose
    .family<GuidancePage, GuidanceFilter?>((ref, filter) async {
      if (!ref.watch(isLoggedInProvider)) {
        return const GuidancePage(requests: []);
      }
      return ref.watch(guidanceRepositoryProvider).list(filter: filter);
    });

final guidanceDetailProvider = FutureProvider.autoDispose
    .family<GuidanceRequest, int>(
      (ref, id) => ref.watch(guidanceRepositoryProvider).detail(id),
    );
