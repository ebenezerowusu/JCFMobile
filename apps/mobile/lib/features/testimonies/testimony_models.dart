import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers.dart';
import '../auth/auth_controller.dart';

/// Testimonies (design 17): people's own words, shown with care — the
/// chosen name, the centre and the date; no likes or comments. Anyone may
/// read published ones; sharing needs an account (D-64). The writer
/// chooses how their name appears and whether the website may use it, an
/// editor reads every one first, and any edit is the writer's to approve
/// (D-63). Photos are not taken from the app (D-283).

const testimonyTitleMaxLength = 120;
const testimonyBodyMaxLength = 2000;
const testimonyBodyMinLength = 20;

enum TestimonyTheme {
  peace,
  practice,
  family,
  gratitude,
  other;

  static TestimonyTheme parse(Object? raw) => TestimonyTheme.values.firstWhere(
    (t) => t.name == raw,
    orElse: () => TestimonyTheme.other,
  );
}

enum TestimonyStatus {
  submitted,
  inReview,
  changesSuggested,
  published,
  declined,
  withdrawn;

  static TestimonyStatus parse(Object? raw) => switch (raw) {
    'in_review' => inReview,
    'changes_suggested' => changesSuggested,
    'published' => published,
    'declined' => declined,
    'withdrawn' => withdrawn,
    _ => submitted,
  };
}

/// How the writer's name appears (17.4).
enum NameDisplay {
  short,
  full,
  anonymous;

  static NameDisplay parse(Object? raw) => NameDisplay.values.firstWhere(
    (n) => n.name == raw,
    orElse: () => NameDisplay.short,
  );
}

DateTime? _date(Object? raw) =>
    DateTime.tryParse(raw as String? ?? '')?.toLocal();

String _str(Object? raw) => raw is String ? raw : '';

int _int(Object? raw) => raw is int ? raw : (raw is num ? raw.toInt() : 0);

@immutable
class Testimony {
  const Testimony({
    required this.id,
    required this.title,
    required this.body,
    this.theme = TestimonyTheme.other,
    this.authorName,
    this.centre = '',
    this.publishedAt,
    this.healthNote = false,
    this.status = TestimonyStatus.published,
    this.nameDisplay = NameDisplay.short,
    this.websiteConsent = false,
    this.submittedAt,
    this.suggestedBody = '',
    this.editorNote = '',
    this.declineReason = '',
    this.canWithdraw = false,
  });

  final int id;
  final String title;
  final String body;
  final TestimonyTheme theme;

  /// Null for an anonymous testimony: the name never reaches the app.
  final String? authorName;
  final String centre;
  final DateTime? publishedAt;

  /// "A personal experience, not medical advice" (D-62).
  final bool healthNote;

  // The writer's own view (17.6, 17.7).
  final TestimonyStatus status;
  final NameDisplay nameDisplay;
  final bool websiteConsent;
  final DateTime? submittedAt;
  final String suggestedBody;
  final String editorNote;
  final String declineReason;
  final bool canWithdraw;

  bool get anonymous => authorName == null || authorName!.isEmpty;

  factory Testimony.fromJson(Map<String, dynamic> json) {
    final author = json['author_name'];
    return Testimony(
      id: _int(json['id']),
      title: _str(json['title']),
      body: _str(json['body']),
      theme: TestimonyTheme.parse(json['theme']),
      authorName:
          json['anonymous'] == true || author is! String || author.isEmpty
          ? null
          : author,
      centre: _str(json['centre']),
      publishedAt: _date(json['published_at']),
      healthNote: json['health_note'] as bool? ?? false,
      status: TestimonyStatus.parse(json['status'] ?? 'published'),
      nameDisplay: NameDisplay.parse(json['name_display']),
      websiteConsent: json['website_consent'] as bool? ?? false,
      submittedAt: _date(json['submitted_at']),
      suggestedBody: _str(json['suggested_body']),
      editorNote: _str(json['editor_note']),
      declineReason: _str(json['decline_reason']),
      canWithdraw: json['can_withdraw'] as bool? ?? false,
    );
  }
}

/// A testimony being written (17.3, 17.4), kept on the device as a draft.
@immutable
class TestimonyDraft {
  const TestimonyDraft({
    this.title = '',
    this.body = '',
    this.theme,
    this.nameDisplay = NameDisplay.short,
    this.websiteConsent = false,
  });

  final String title;
  final String body;
  final TestimonyTheme? theme;
  final NameDisplay nameDisplay;
  final bool websiteConsent;

  bool get isEmpty => title.trim().isEmpty && body.trim().isEmpty;

  bool get ready =>
      title.trim().isNotEmpty &&
      title.trim().length <= testimonyTitleMaxLength &&
      body.trim().length >= testimonyBodyMinLength &&
      body.trim().length <= testimonyBodyMaxLength &&
      theme != null;

  TestimonyDraft copyWith({
    String? title,
    String? body,
    TestimonyTheme? theme,
    NameDisplay? nameDisplay,
    bool? websiteConsent,
  }) => TestimonyDraft(
    title: title ?? this.title,
    body: body ?? this.body,
    theme: theme ?? this.theme,
    nameDisplay: nameDisplay ?? this.nameDisplay,
    websiteConsent: websiteConsent ?? this.websiteConsent,
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'body': body,
    'theme': theme?.name,
  };

  static TestimonyDraft? fromJson(Object? json) {
    if (json is! Map) return null;
    final theme = json['theme'];
    return TestimonyDraft(
      title: _str(json['title']),
      body: _str(json['body']),
      theme: theme is String ? TestimonyTheme.parse(theme) : null,
    );
  }
}

class TestimonyRejected implements Exception {
  const TestimonyRejected(this.code, [this.message = '']);

  final String code;
  final String message;
}

class TestimonyNotFound implements Exception {
  const TestimonyNotFound();
}

// ---------------------------------------------------------------------------
// Draft: kept on this device while writing; cleared on send and at sign-out
// ---------------------------------------------------------------------------

abstract class TestimonyDraftStore {
  Future<TestimonyDraft?> read();
  Future<void> write(TestimonyDraft draft);
  Future<void> clear();
}

class PrefsTestimonyDraftStore implements TestimonyDraftStore {
  static const _key = 'testimony_draft.v1';

  @override
  Future<TestimonyDraft?> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      return raw == null ? null : TestimonyDraft.fromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(TestimonyDraft draft) async {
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

final testimonyDraftStoreProvider = Provider<TestimonyDraftStore>(
  (ref) => PrefsTestimonyDraftStore(),
);

// ---------------------------------------------------------------------------
// Repository
// ---------------------------------------------------------------------------

class TestimoniesRepository {
  TestimoniesRepository(this._dio);

  final Dio _dio;

  Future<List<Testimony>> feed({TestimonyTheme? theme}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'testimonies/',
      queryParameters: {'theme': ?theme?.name},
    );
    return [
      for (final row in (res.data?['results'] as List? ?? const []))
        Testimony.fromJson(row as Map<String, dynamic>),
    ];
  }

  Future<Testimony> detail(int id) =>
      _call(() => _dio.get<Map<String, dynamic>>('testimonies/$id/'));

  /// Sending is the writer's consent to publication as chosen (D-284).
  Future<Testimony> submit(TestimonyDraft draft) => _call(
    () => _dio.post<Map<String, dynamic>>(
      'testimonies/',
      data: {
        'title': draft.title.trim(),
        'body': draft.body.trim(),
        'theme': (draft.theme ?? TestimonyTheme.other).name,
        'name_display': draft.nameDisplay.name,
        'website_consent': draft.websiteConsent,
        'consent': true,
      },
    ),
  );

  Future<List<Testimony>> mine() async {
    final res = await _dio.get<Map<String, dynamic>>('testimonies/mine/');
    return [
      for (final row in (res.data?['results'] as List? ?? const []))
        Testimony.fromJson(row as Map<String, dynamic>),
    ];
  }

  Future<Testimony> myOne(int id) =>
      _call(() => _dio.get<Map<String, dynamic>>('testimonies/mine/$id/'));

  Future<Testimony> approveEdit(int id) => _call(
    () => _dio.post<Map<String, dynamic>>('testimonies/mine/$id/approve-edit/'),
  );

  Future<Testimony> keepOriginal(int id) => _call(
    () =>
        _dio.post<Map<String, dynamic>>('testimonies/mine/$id/keep-original/'),
  );

  Future<Testimony> withdraw(int id) => _call(
    () => _dio.post<Map<String, dynamic>>('testimonies/mine/$id/withdraw/'),
  );

  Future<Testimony> _call(
    Future<Response<Map<String, dynamic>>> Function() send,
  ) async {
    try {
      final res = await send();
      return Testimony.fromJson(res.data!);
    } on DioException catch (error) {
      final code = error.response?.statusCode;
      final data = error.response?.data;
      if (code == 404) throw const TestimonyNotFound();
      if (code != null && code >= 400 && code < 500 && data is Map) {
        throw TestimonyRejected(
          data['code'] as String? ?? 'rejected',
          data['detail'] as String? ?? '',
        );
      }
      rethrow;
    }
  }
}

final testimoniesRepositoryProvider = Provider<TestimoniesRepository>(
  (ref) => TestimoniesRepository(ref.watch(dioProvider)),
);

/// Published testimonies, for everyone (guests too).
final testimonyFeedProvider = FutureProvider.autoDispose
    .family<List<Testimony>, TestimonyTheme?>(
      (ref, theme) =>
          ref.watch(testimoniesRepositoryProvider).feed(theme: theme),
    );

final testimonyProvider = FutureProvider.autoDispose.family<Testimony, int>(
  (ref, id) => ref.watch(testimoniesRepositoryProvider).detail(id),
);

final myTestimoniesProvider = FutureProvider.autoDispose<List<Testimony>>((
  ref,
) {
  if (!ref.watch(isLoggedInProvider)) return const [];
  return ref.watch(testimoniesRepositoryProvider).mine();
});

final myTestimonyProvider = FutureProvider.autoDispose.family<Testimony, int>(
  (ref, id) => ref.watch(testimoniesRepositoryProvider).myOne(id),
);
