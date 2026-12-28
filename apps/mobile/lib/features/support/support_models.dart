import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jcf_api_client/jcf_api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers.dart';
import '../auth/auth_controller.dart';

/// Settings, help and privacy (designs 21.9, 21.12–21.14, 22.18–22.20), as
/// JCFAdmin's support app sends them under `support/` and `privacy/`.
///
/// Problem reports and data requests carry only what the person typed and
/// chose to include (D-325): the app version and screen go only with the
/// "include" switch on, a screenshot only when they attach one, and none of
/// it is ever logged on the phone.

String _str(Object? raw) => raw is String ? raw : (raw == null ? '' : '$raw');
int _int(Object? raw) => raw is int ? raw : (raw is num ? raw.toInt() : 0);
DateTime? _date(Object? raw) =>
    raw is String && raw.isNotEmpty ? DateTime.tryParse(raw)?.toLocal() : null;

// ---------------------------------------------------------------------------
// 21.12–21.13 Support info
// ---------------------------------------------------------------------------

@immutable
class SupportCentre {
  const SupportCentre({
    required this.id,
    required this.name,
    this.phone = '',
    this.email = '',
    this.whatsappLink = '',
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final String whatsappLink;

  factory SupportCentre.fromJson(Map<String, dynamic> json) => SupportCentre(
    id: _str(json['id']),
    name: _str(json['name']),
    phone: _str(json['phone']),
    email: _str(json['email']),
    whatsappLink: _str(json['whatsapp_link']),
  );
}

@immutable
class SocialLink {
  const SocialLink(this.name, this.url);
  final String name;
  final String url;
}

@immutable
class SupportInfo {
  const SupportInfo({
    this.whatsapp = '',
    this.email = '',
    this.phone = '',
    this.officeDays = const [1, 2, 3, 4, 5],
    this.opens = '09:00',
    this.closes = '17:00',
    this.centres = 0,
    this.teachings = 0,
    this.languages = 0,
    this.website = '',
    this.storyUrl = '',
    this.social = const [],
    this.centre,
  });

  final String whatsapp;
  final String email;
  final String phone;

  /// ISO weekdays, Monday = 1.
  final List<int> officeDays;

  /// "09:00".
  final String opens;
  final String closes;
  final int centres;
  final int teachings;
  final int languages;
  final String website;
  final String storyUrl;
  final List<SocialLink> social;

  /// The signed-in person's centre, when it is active.
  final SupportCentre? centre;

  bool get hasChannels =>
      whatsapp.isNotEmpty || email.isNotEmpty || phone.isNotEmpty;

  factory SupportInfo.fromJson(Map<String, dynamic> json) {
    final channels = json['channels'] is Map
        ? Map<String, dynamic>.from(json['channels'] as Map)
        : const <String, dynamic>{};
    final about = json['about'] is Map
        ? Map<String, dynamic>.from(json['about'] as Map)
        : const <String, dynamic>{};
    final days = json['office_days'];
    return SupportInfo(
      whatsapp: _str(channels['whatsapp']),
      email: _str(channels['email']),
      phone: _str(channels['phone']),
      officeDays: days is List
          ? [
              for (final d in days)
                if (d is int && d >= 1 && d <= 7) d,
            ]
          : const [1, 2, 3, 4, 5],
      opens: _str(json['office_opens']).isEmpty
          ? '09:00'
          : _str(json['office_opens']),
      closes: _str(json['office_closes']).isEmpty
          ? '17:00'
          : _str(json['office_closes']),
      centres: _int(about['centres']),
      teachings: _int(about['teachings']),
      languages: _int(about['languages']),
      website: _str(about['website']),
      storyUrl: _str(about['story_url']),
      social: [
        for (final s in (about['social'] as List? ?? const []))
          if (s is Map && _str(s['url']).isNotEmpty)
            SocialLink(_str(s['name']), _str(s['url'])),
      ],
      centre: json['centre'] is Map
          ? SupportCentre.fromJson(
              Map<String, dynamic>.from(json['centre'] as Map),
            )
          : null,
    );
  }
}

// ---------------------------------------------------------------------------
// 22.19 FAQ
// ---------------------------------------------------------------------------

/// FAQ categories (the server's keys; labels come from the app's strings).
const faqCategories = [
  'account',
  'payments',
  'practice',
  'learning',
  'programmes',
  'app',
];

@immutable
class FaqEntry {
  const FaqEntry({
    required this.id,
    required this.category,
    required this.question,
    required this.answer,
  });

  final String id;
  final String category;
  final String question;
  final String answer;

  factory FaqEntry.fromJson(Map<String, dynamic> json) => FaqEntry(
    id: _str(json['id']),
    category: _str(json['category']).toLowerCase(),
    question: _str(json['question']),
    answer: _str(json['answer']),
  );
}

@immutable
class FaqPage {
  const FaqPage(this.entries, {this.fallback = false});
  final List<FaqEntry> entries;

  /// Not yet in the reader's language: shown in English.
  final bool fallback;
}

// ---------------------------------------------------------------------------
// 22.20 Problem reports
// ---------------------------------------------------------------------------

enum ProblemCategory { broken, payment, content, other }

const problemDetailsMax = 1000;

/// What a report carries besides the words, sent only with the switch on.
@immutable
class ReportContext {
  const ReportContext({
    this.appVersion = '',
    this.platform = '',
    this.osVersion = '',
    this.locale = '',
    this.screen = '',
  });

  final String appVersion;
  final String platform;
  final String osVersion;
  final String locale;
  final String screen;
}

@immutable
class ProblemReportDraft {
  const ProblemReportDraft({
    required this.category,
    required this.details,
    this.context,
    this.screenshot,
  });

  final ProblemCategory category;
  final String details;

  /// Null when the person switched "include" off: nothing is sent.
  final ReportContext? context;
  final Uint8List? screenshot;
}

@immutable
class ProblemReport {
  const ProblemReport({
    required this.id,
    required this.reference,
    this.category = 'other',
    this.details = '',
    this.status = 'open',
    this.createdAt,
    this.reply = '',
    this.repliedAt,
  });

  final String id;
  final String reference;
  final String category;
  final String details;

  /// open · in_progress · resolved · closed
  final String status;
  final DateTime? createdAt;
  final String reply;
  final DateTime? repliedAt;

  factory ProblemReport.fromJson(Map<String, dynamic> json) => ProblemReport(
    id: _str(json['id']),
    reference: _str(json['reference']),
    category: _str(json['category']).toLowerCase(),
    details: _str(json['details']),
    status: _str(json['status']).isEmpty
        ? 'open'
        : _str(json['status']).toLowerCase(),
    createdAt: _date(json['created_at']),
    reply: _str(json['reply']),
    repliedAt: _date(json['replied_at']),
  );
}

// ---------------------------------------------------------------------------
// 21.9 Data requests
// ---------------------------------------------------------------------------

/// A data export (D-89) or account deletion (D-88) request.
@immutable
class PrivacyRequest {
  const PrivacyRequest({
    required this.id,
    required this.status,
    this.createdAt,
    this.completedAt,
    this.dueBy,
  });

  final String id;

  /// pending · in_progress · completed · declined · cancelled
  final String status;
  final DateTime? createdAt;
  final DateTime? completedAt;
  final DateTime? dueBy;

  bool get isOpen => status == 'pending' || status == 'in_progress';
  bool get isPending => status == 'pending';

  factory PrivacyRequest.fromJson(Map<String, dynamic> json) => PrivacyRequest(
    id: _str(json['id']),
    status: _str(json['status']).toLowerCase(),
    createdAt: _date(json['created_at']),
    completedAt: _date(json['completed_at']),
    dueBy: _date(json['due_by']),
  );
}

@immutable
class PrivacyStatus {
  const PrivacyStatus({this.dataExport, this.accountDeletion});
  final PrivacyRequest? dataExport;
  final PrivacyRequest? accountDeletion;

  factory PrivacyStatus.fromJson(Map<String, dynamic> json) => PrivacyStatus(
    dataExport: json['data_export'] is Map
        ? PrivacyRequest.fromJson(
            Map<String, dynamic>.from(json['data_export'] as Map),
          )
        : null,
    accountDeletion: json['account_deletion'] is Map
        ? PrivacyRequest.fromJson(
            Map<String, dynamic>.from(json['account_deletion'] as Map),
          )
        : null,
  );
}

class SupportRejected implements Exception {
  const SupportRejected(this.code, {this.field = ''});
  final String code;
  final String field;
  @override
  String toString() => 'SupportRejected($code)';
}

// ---------------------------------------------------------------------------
// Repository
// ---------------------------------------------------------------------------

class SupportRepository {
  SupportRepository(this._dio);

  final Dio _dio;

  Future<SupportInfo> info() =>
      _call(() => _dio.get('support'), SupportInfo.fromJson);

  Future<FaqPage> faq({String query = '', String? category}) => _call(
    () => _dio.get(
      'support/faq',
      queryParameters: {
        if (query.trim().isNotEmpty) 'q': query.trim(),
        'category': ?category?.toUpperCase(),
      },
    ),
    (json) => FaqPage([
      for (final r in (json['results'] as List? ?? const []))
        if (r is Map<String, dynamic>) FaqEntry.fromJson(r),
    ], fallback: json['fallback'] == true),
  );

  Future<void> faqHelpful(String id, bool helpful) => _call(
    () => _dio.post('support/faq/$id/helpful', data: {'helpful': helpful}),
    (_) {},
  );

  /// A screenshot goes straight to private storage first (signed in only)
  /// and travels as its key.
  Future<ProblemReport> report(ProblemReportDraft draft) async {
    final c = draft.context;
    final shot = draft.screenshot;
    final key = shot == null ? null : await _uploadScreenshot(shot);
    final fields = <String, Object>{
      'category': draft.category.name.toUpperCase(),
      'details': draft.details.trim(),
      'include_context': c != null,
      if (c != null) ...{
        'app_version': c.appVersion,
        'platform': c.platform,
        'os_version': c.osVersion,
        'locale': c.locale,
        'screen': c.screen,
      },
    };
    return _call(
      () => _dio.post(
        'support/problems',
        data: {...fields, 'screenshot_key': ?key},
      ),
      ProblemReport.fromJson,
    );
  }

  Future<String> _uploadScreenshot(Uint8List bytes) async {
    final Map<String, dynamic> link;
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        'support/problems/screenshot',
        data: {'content_type': 'image/jpeg', 'size_bytes': bytes.length},
      );
      link = res.data ?? const {};
    } on DioException catch (error) {
      // Guests (401) and a server without file storage (503) cannot attach.
      final code = error.response?.statusCode;
      if (code == 401 || code == 503) {
        throw const SupportRejected('screenshots_off', field: 'screenshot');
      }
      throw _refusal(error);
    }
    try {
      // A signed link: no Authorization header (AuthInterceptor skips it).
      await _dio.put<void>(
        _str(link['upload_url']),
        data: bytes,
        options: Options(
          contentType: 'image/jpeg',
          headers: {Headers.contentLengthHeader: bytes.length},
          extra: {AuthInterceptor.signInStep: true},
        ),
      );
    } on DioException {
      throw const SupportRejected('invalid_screenshot', field: 'screenshot');
    }
    return _str(link['key']);
  }

  Future<List<ProblemReport>> myReports() async {
    try {
      final res = await _dio.get<List<dynamic>>('support/problems');
      return [
        for (final r in res.data ?? const [])
          if (r is Map<String, dynamic>) ProblemReport.fromJson(r),
      ];
    } on DioException catch (error) {
      throw _refusal(error);
    }
  }

  Future<PrivacyStatus> privacy() =>
      _call(() => _dio.get('me/privacy'), PrivacyStatus.fromJson);

  Future<PrivacyRequest> requestExport() =>
      _call(() => _dio.post('me/privacy/data-export'), PrivacyRequest.fromJson);

  Future<PrivacyRequest> requestDeletion({String reason = ''}) => _call(
    () => _dio.post(
      'me/privacy/account-deletion',
      data: {'confirm': true, 'reason': reason.trim()},
    ),
    PrivacyRequest.fromJson,
  );

  Future<PrivacyRequest> cancelDeletion() => _call(
    () => _dio.post('me/privacy/account-deletion/cancel'),
    PrivacyRequest.fromJson,
  );

  Future<T> _call<T>(
    Future<Response<dynamic>> Function() send,
    T Function(Map<String, dynamic>) parse,
  ) async {
    try {
      final res = await send();
      final data = res.data;
      return parse(data is Map<String, dynamic> ? data : const {});
    } on DioException catch (error) {
      throw _refusal(error);
    }
  }

  /// A 4xx in the app's words: JIVA's 422 list gives its first entry's
  /// code and field; 404 and 409 (data requests) read as not_found and
  /// not_cancellable.
  static Object _refusal(DioException error) {
    final code = error.response?.statusCode;
    final data = error.response?.data;
    if (code == null || code < 400 || code >= 500) return error;
    final detail = data is Map ? data['detail'] : null;
    if (detail is List && detail.isNotEmpty && detail.first is Map) {
      final first = detail.first as Map;
      return SupportRejected(
        _str(first['code']).isEmpty ? 'invalid_value' : _str(first['code']),
        field: _str(first['field']),
      );
    }
    return SupportRejected(switch (code) {
      404 => 'not_found',
      409 => 'not_cancellable',
      429 => 'too_many_requests',
      _ => 'rejected',
    });
  }
}

// ---------------------------------------------------------------------------
// Device services
// ---------------------------------------------------------------------------

/// "Helping us improve" (21.9, D-90, D-330). There is no analytics or
/// crash-reporting tool in the app yet, so these only record the person's
/// choice on this phone, ready for when one is added; nothing is sent.
@immutable
class ImprovePrefs {
  const ImprovePrefs({this.usageStats = true, this.crashReports = true});
  final bool usageStats;
  final bool crashReports;
}

abstract interface class ImprovePrefsStore {
  Future<ImprovePrefs> read();
  Future<void> write(ImprovePrefs prefs);
}

class SharedPrefsImproveStore implements ImprovePrefsStore {
  static const _usage = 'privacy.usage_stats';
  static const _crash = 'privacy.crash_reports';

  @override
  Future<ImprovePrefs> read() async {
    try {
      final p = await SharedPreferences.getInstance();
      return ImprovePrefs(
        usageStats: p.getBool(_usage) ?? true,
        crashReports: p.getBool(_crash) ?? true,
      );
    } catch (_) {
      return const ImprovePrefs();
    }
  }

  @override
  Future<void> write(ImprovePrefs prefs) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(_usage, prefs.usageStats);
      await p.setBool(_crash, prefs.crashReports);
    } catch (_) {}
  }
}

/// Picks one screenshot for a report (22.20), only when asked.
abstract interface class ScreenshotPicker {
  Future<Uint8List?> pick();
}

class GalleryScreenshotPicker implements ScreenshotPicker {
  const GalleryScreenshotPicker();

  @override
  Future<Uint8List?> pick() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 80,
      );
      return file == null ? null : await file.readAsBytes();
    } catch (_) {
      return null;
    }
  }
}

// ---------------------------------------------------------------------------
// Providers
// ---------------------------------------------------------------------------

final supportRepositoryProvider = Provider<SupportRepository>(
  (ref) => SupportRepository(ref.watch(dioProvider)),
);

final supportInfoProvider = FutureProvider.autoDispose<SupportInfo>(
  (ref) => ref.watch(supportRepositoryProvider).info(),
);

final faqProvider = FutureProvider.autoDispose
    .family<FaqPage, (String, String?)>(
      (ref, args) => ref
          .watch(supportRepositoryProvider)
          .faq(query: args.$1, category: args.$2),
    );

final myReportsProvider = FutureProvider.autoDispose<List<ProblemReport>>((
  ref,
) {
  if (!ref.watch(isLoggedInProvider)) return const [];
  return ref.watch(supportRepositoryProvider).myReports();
});

final privacyStatusProvider = FutureProvider.autoDispose<PrivacyStatus?>((ref) {
  if (!ref.watch(isLoggedInProvider)) return null;
  return ref.watch(supportRepositoryProvider).privacy();
});

final improvePrefsStoreProvider = Provider<ImprovePrefsStore>(
  (ref) => SharedPrefsImproveStore(),
);

class ImprovePrefsController extends AsyncNotifier<ImprovePrefs> {
  @override
  Future<ImprovePrefs> build() => ref.read(improvePrefsStoreProvider).read();

  Future<void> set({bool? usageStats, bool? crashReports}) async {
    final now = state.asData?.value ?? const ImprovePrefs();
    final next = ImprovePrefs(
      usageStats: usageStats ?? now.usageStats,
      crashReports: crashReports ?? now.crashReports,
    );
    state = AsyncData(next);
    await ref.read(improvePrefsStoreProvider).write(next);
  }
}

final improvePrefsProvider =
    AsyncNotifierProvider<ImprovePrefsController, ImprovePrefs>(
      ImprovePrefsController.new,
    );

final screenshotPickerProvider = Provider<ScreenshotPicker>(
  (ref) => const GalleryScreenshotPicker(),
);
