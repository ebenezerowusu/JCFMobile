import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';

import 'package:jcf_mobile/core/states/app_states.dart';
import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/centres/centre_services.dart';
import 'package:jcf_mobile/features/downloads/download_controller.dart';
import 'package:jcf_mobile/features/downloads/download_models.dart';
import 'package:jcf_mobile/features/lessons/content_language.dart';
import 'package:jcf_mobile/features/lessons/teaching_models.dart';
import 'package:jcf_mobile/features/practice/practice_reminders.dart';
import 'package:jcf_mobile/features/profile/profile_models.dart';
import 'package:jcf_mobile/features/settings/about_screens.dart';
import 'package:jcf_mobile/features/settings/delete_downloads_sheet.dart';
import 'package:jcf_mobile/features/settings/settings_screen.dart';
import 'package:jcf_mobile/features/support/support_models.dart';
import 'package:jcf_mobile/features/support/support_routes.dart';
import 'package:jcf_mobile/features/support/support_screens.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

import 'profile_fakes.dart' show FakeProfileRepository, aProfile;

/// Fakes and harness for Settings (design 21) and the shared system
/// screens (design 22): no network, no platform, no storage.

DownloadRecord aDownload(
  String key, {
  int bytes = 100 * 1024 * 1024,
  String? course,
}) => DownloadRecord(
  key: key,
  kind: 'teaching',
  objectId: key.hashCode & 0xffff,
  title: 'Teaching $key',
  url: 'https://x/$key.mp3',
  filename: '$key.mp3',
  totalBytes: bytes,
  receivedBytes: bytes,
  status: DownloadStatus.done,
  courseSlug: course,
);

class FakeDownloads extends DownloadController {
  FakeDownloads(this.initial);

  final List<DownloadRecord> initial;
  final List<String?> deleteAllCalls = [];

  @override
  DownloadsState build() => DownloadsState(
    records: {for (final r in initial) r.key: r},
    loaded: true,
  );

  @override
  Future<void> ensureLoaded() async {}

  @override
  Future<void> deleteAll({String? keepCourse}) async {
    deleteAllCalls.add(keepCourse);
    state = state.copyWith(
      records: {
        for (final e in state.records.entries)
          if (keepCourse != null && e.value.courseSlug == keepCourse)
            e.key: e.value,
      },
    );
  }
}

class FakeReminders extends PracticeRemindersController {
  FakeReminders(this.reminders);
  final List<PracticeReminder> reminders;

  @override
  PracticeRemindersState build() =>
      PracticeRemindersState(reminders: reminders, loaded: true);

  @override
  Future<void> ensureLoaded() async {}
}

class FakeContentLanguage extends ContentLanguageController {
  @override
  Future<ContentLanguagePrefs> build() async => const ContentLanguagePrefs(
    languages: ['en', 'tw'],
    available: [
      FacetValue(value: 'en', label: 'English', count: 1240),
      FacetValue(value: 'tw', label: 'Twi', count: 310),
    ],
  );
}

class FakeAuth extends AuthController {
  FakeAuth(this.member);
  final Member? member;

  @override
  Future<Member?> build() async => member;
}

Member aMember({bool student = false}) => Member(
  id: '7',
  fullName: 'Ama Owusu',
  email: 'ama.owusu@example.com',
  phone: '+233200000182',
  isMember: true,
  isStudent: student,
);

class SettingsProfileRepo extends FakeProfileRepository {
  final List<Map<String, bool?>> prefCalls = [];
  bool failPrefs = false;

  @override
  Future<ProfileData> setPreferences({
    bool? showNameInGroups,
    bool? showNameOnTestimonies,
  }) async {
    prefCalls.add({
      'groups': showNameInGroups,
      'testimonies': showNameOnTestimonies,
    });
    if (failPrefs) throw Exception('offline');
    return profileData = profileData.copyWith(
      showNameInGroups: showNameInGroups,
      showNameOnTestimonies: showNameOnTestimonies,
    );
  }
}

class FakeSupportRepo extends SupportRepository {
  FakeSupportRepo() : super(Dio());

  SupportInfo infoData = const SupportInfo(
    whatsapp: '+233 30 000 0100',
    email: 'support@jcf.example',
    phone: '+233 30 000 0100',
    centres: 5,
    teachings: 1550,
    languages: 2,
    website: 'https://www.jancosmicfoundation.org',
    centre: SupportCentre(id: 'c1', name: 'Accra Centre', phone: '+233 30 1'),
  );
  bool infoFails = false;
  List<FaqEntry> faqEntries = const [
    FaqEntry(
      id: 'f1',
      category: 'account',
      question: 'Why can’t I create an account?',
      answer: 'Accounts come from your centre’s records.',
    ),
    FaqEntry(
      id: 'f2',
      category: 'payments',
      question: 'Is my payment safe?',
      answer: 'Payments are handled by Paystack.',
    ),
  ];
  bool faqFallback = false;
  final List<(String, String?)> faqQueries = [];
  final List<(String, bool)> votes = [];
  final List<ProblemReportDraft> reports = [];
  String? reportRejects;
  List<ProblemReport> mine = const [];
  PrivacyStatus status = const PrivacyStatus();
  int exports = 0;
  final List<String> deletions = [];
  int cancels = 0;

  @override
  Future<SupportInfo> info() async {
    if (infoFails) throw Exception('offline');
    return infoData;
  }

  @override
  Future<FaqPage> faq({String query = '', String? category}) async {
    faqQueries.add((query, category));
    final q = query.toLowerCase();
    return FaqPage([
      for (final e in faqEntries)
        if ((category == null || e.category == category) &&
            (q.isEmpty ||
                e.question.toLowerCase().contains(q) ||
                e.answer.toLowerCase().contains(q)))
          e,
    ], fallback: faqFallback);
  }

  @override
  Future<void> faqHelpful(String id, bool helpful) async =>
      votes.add((id, helpful));

  @override
  Future<ProblemReport> report(ProblemReportDraft draft) async {
    if (reportRejects != null) throw SupportRejected(reportRejects!);
    reports.add(draft);
    return const ProblemReport(id: 'p1', reference: 'JCF-PR-000001');
  }

  @override
  Future<List<ProblemReport>> myReports() async => mine;

  @override
  Future<PrivacyStatus> privacy() async => status;

  @override
  Future<PrivacyRequest> requestExport() async {
    exports++;
    final r = PrivacyRequest(
      id: 'x1',
      status: 'pending',
      createdAt: DateTime(2026, 12, 6),
      dueBy: DateTime(2027, 1, 5),
    );
    status = PrivacyStatus(
      dataExport: r,
      accountDeletion: status.accountDeletion,
    );
    return r;
  }

  @override
  Future<PrivacyRequest> requestDeletion({String reason = ''}) async {
    deletions.add(reason);
    final r = PrivacyRequest(
      id: 'd2',
      status: 'pending',
      createdAt: DateTime(2026, 12, 6),
      dueBy: DateTime(2027, 1, 5),
    );
    status = PrivacyStatus(dataExport: status.dataExport, accountDeletion: r);
    return r;
  }

  @override
  Future<PrivacyRequest> cancelDeletion() async {
    cancels++;
    status = PrivacyStatus(dataExport: status.dataExport);
    return const PrivacyRequest(id: 'd2', status: 'cancelled');
  }
}

class MemoryImproveStore implements ImprovePrefsStore {
  ImprovePrefs saved = const ImprovePrefs();
  int writes = 0;

  @override
  Future<ImprovePrefs> read() async => saved;

  @override
  Future<void> write(ImprovePrefs prefs) async {
    writes++;
    saved = prefs;
  }
}

class FakeScreenshots implements ScreenshotPicker {
  Uint8List? next = Uint8List.fromList(List.filled(32, 9));
  int asked = 0;

  @override
  Future<Uint8List?> pick() async {
    asked++;
    return next;
  }
}

class FakeShare implements ShareService {
  final List<String> calls = [];

  @override
  Future<void> copy(String text) async => calls.add('copy:$text');

  @override
  Future<void> system(String text, {String? subject}) async =>
      calls.add('system:$text');

  @override
  Future<bool> whatsapp(String text) async {
    calls.add('whatsapp:$text');
    return true;
  }
}

class FakeSettingsOpener implements AppSettingsOpener {
  int opened = 0;

  @override
  Future<bool> open() async {
    opened++;
    return true;
  }
}

class FakeLauncher implements CentreLauncher {
  final List<String> calls = [];

  @override
  Future<bool> call(String phone) async {
    calls.add('call:$phone');
    return true;
  }

  @override
  Future<void> copy(String text) async => calls.add('copy:$text');

  @override
  Future<bool> directions(
    MapApp app, {
    double? latitude,
    double? longitude,
    String query = '',
  }) async => true;

  @override
  Future<bool> email(String address, {String subject = ''}) async {
    calls.add('email:$address');
    return true;
  }

  @override
  Future<bool> openLink(String url) async {
    calls.add('link:$url');
    return true;
  }
}

late FakeSupportRepo supportRepo;
late SettingsProfileRepo stProfile;
late MemoryImproveStore improveStore;
late FakeScreenshots screenshots;
late FakeShare share;
late FakeSettingsOpener settingsOpener;
late FakeLauncher launcher;
late FakeDownloads fakeDownloads;
List<DownloadRecord> stDownloads = [];
List<PracticeReminder> stReminders = [];
String? stLevelCourse;

void resetSettings() {
  supportRepo = FakeSupportRepo();
  stProfile = SettingsProfileRepo()..profileData = aProfile();
  improveStore = MemoryImproveStore();
  screenshots = FakeScreenshots();
  share = FakeShare();
  settingsOpener = FakeSettingsOpener();
  launcher = FakeLauncher();
  stDownloads = [];
  stReminders = [];
  stLevelCourse = null;
}

List settingsOverrides({Member? member, bool? loggedIn}) {
  fakeDownloads = FakeDownloads(stDownloads);
  return [
    authControllerProvider.overrideWith(() => FakeAuth(member)),
    isLoggedInProvider.overrideWith((ref) => loggedIn ?? member != null),
    downloadControllerProvider.overrideWith(() => fakeDownloads),
    practiceRemindersProvider.overrideWith(() => FakeReminders(stReminders)),
    contentLanguageProvider.overrideWith(FakeContentLanguage.new),
    supportRepositoryProvider.overrideWithValue(supportRepo),
    profileRepositoryProvider.overrideWithValue(stProfile),
    improvePrefsStoreProvider.overrideWithValue(improveStore),
    screenshotPickerProvider.overrideWithValue(screenshots),
    shareServiceProvider.overrideWithValue(share),
    appSettingsOpenerProvider.overrideWithValue(settingsOpener),
    centreLauncherProvider.overrideWithValue(launcher),
    currentLevelCourseProvider.overrideWith((ref) async => stLevelCourse),
    deviceDetailsProvider.overrideWithValue(
      const DeviceDetails(system: 'ios', systemVersion: '18.1'),
    ),
    reportDeviceProvider.overrideWithValue(('ios', '18.1')),
  ];
}

/// The paths settings links to that live elsewhere: a stub page each.
const stubPaths = [
  '/settings/language',
  '/settings/notifications',
  '/notifications/preferences',
  '/lessons',
  '/lessons/languages',
  '/lessons/downloads',
  '/lessons/downloads/manage',
  '/practice/reminders',
  '/practice/journey',
  '/legal/terms',
  '/legal/privacy',
  '/login',
  '/home',
  '/centres',
  '/centres/:id',
  '/guidance',
];

Widget settingsApp(
  String location, {
  Member? member,
  bool? loggedIn,
  double textScale = 1,
  Locale locale = const Locale('en'),
  Widget? home,
}) {
  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      ...settingsSupportRoutes,
      if (home != null)
        GoRoute(
          path: '/test',
          builder: (_, _) => Scaffold(body: home),
        ),
      for (final path in stubPaths)
        GoRoute(
          path: path,
          builder: (_, s) => Scaffold(body: Text('stub ${s.uri.path}')),
        ),
    ],
  );
  return ProviderScope(
    overrides: [...settingsOverrides(member: member, loggedIn: loggedIn)],
    child: MaterialApp.router(
      routerConfig: router,
      locale: locale,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}
