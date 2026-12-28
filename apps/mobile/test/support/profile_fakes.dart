import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/centres/centre_models.dart';
import 'package:jcf_mobile/features/centres/centre_services.dart';
import 'package:jcf_mobile/features/downloads/download_models.dart';
import 'package:jcf_mobile/features/profile/profile_models.dart';
import 'package:jcf_mobile/features/profile/profile_routes.dart';
import 'package:jcf_mobile/features/programs/registration_services.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

/// Fakes and harness for Profile & membership (design 20): no network,
/// no camera, no screen brightness, no Hive, a fixed clock.

/// Thursday 3 December 2026, 9:00.
final profileNow = DateTime(2026, 12, 3, 9);

ProfileData aProfile({
  bool isMember = true,
  bool isStudent = true,
  Set<String> pending = const {},
  int pendingCount = 0,
  bool photosEnabled = true,
  String? photoUrl,
  String? number = 'JCF-M-01482',
}) => ProfileData(
  id: '7',
  fullName: 'Ama Owusu',
  gender: 'Female',
  dateOfBirth: '1991-03-14',
  phone: '+233200000182',
  email: 'ama.owusu@example.com',
  profession: 'Teacher',
  residence: 'Madina, Accra',
  hometown: 'Akropong',
  country: 'Ghana',
  centreId: '1',
  centreName: 'Accra Centre',
  isMember: isMember,
  isStudent: isStudent,
  student: isStudent
      ? const StudentSummary(
          levelNumber: 2,
          levelTitle: 'Awareness & Balance',
          lessonsDone: 7,
          lessonsTotal: 12,
        )
      : null,
  membershipNumber: number,
  onRecordSince: DateTime(2019, 3, 4),
  photoUrl: photoUrl,
  photosEnabled: photosEnabled,
  pendingFields: pending,
  pendingCount: pendingCount,
);

MembershipCard aCard({
  bool active = true,
  String qr = 'https://x/contacts/profile/card/SIGNED/',
}) => MembershipCard(
  fullName: 'Ama Owusu',
  membershipNumber: 'JCF-M-01482',
  centre: 'Accra Centre',
  isMember: true,
  isStudent: true,
  student: const StudentSummary(levelNumber: 2),
  active: active,
  qr: qr,
  updatedAt: DateTime(2026, 12, 3, 9, 14),
);

ActivityItem anItem(
  String source,
  int pk,
  ActivityKind kind,
  DateTime when, {
  String title = '',
  bool hideable = false,
  String route = '',
  String? amount,
  int? minutes,
  String note = '',
  int? week,
  int? streak,
}) => ActivityItem(
  id: '$source:$pk',
  source: source,
  kind: kind,
  occurredAt: when,
  title: title,
  route: route,
  hideable: hideable,
  amount: amount,
  currency: amount == null ? '' : 'GHS',
  minutes: minutes,
  note: note,
  weekSessions: week,
  streakDays: streak,
);

class FakeProfileRepository extends ProfileRepository {
  FakeProfileRepository() : super(Dio());

  ProfileData profileData = aProfile();
  List<ChangeRequest> requests = [];
  MembershipCard? cardData = aCard();
  bool cardFails = false;
  int reissues = 0;
  final List<ProfileDraft> submitted = [];
  final List<String> withdrawn = [];
  final List<String> codeRequests = [];
  final List<String> emailChanges = [];

  /// Off on JIVA for now (D-349); tests of those screens switch them on.
  bool emailChangeOn = false;
  bool secondPhoneOn = false;

  @override
  bool get canChangeEmail => emailChangeOn;

  @override
  bool get hasSecondPhone => secondPhoneOn;
  String validCode = '123456';
  final List<bool> leaderSwitches = [];
  int photoRemovals = 0;
  final Map<ActivityKind?, List<ActivityItem>> activityByKind = {};
  final Map<String, ActivityItem> details = {};
  final List<String> hidden = [];
  final List<String> unhidden = [];

  @override
  Future<ProfileData> profile() async => profileData;

  @override
  Future<List<ChangeRequest>> changes() async => requests;

  @override
  Future<ChangeRequest> submit(ProfileDraft draft) async {
    submitted.add(draft);
    final request = ChangeRequest(
      id: '${90 + submitted.length}',
      status: RequestStatus.pending,
      createdAt: profileNow,
      note: draft.note,
      changes: [
        for (final f in draft.fields)
          ChangeItem(
            field: f,
            before: f == photoField ? '' : profileData.valueOf(f),
            after: f == photoField ? 'photo' : draft.changes[f]!,
          ),
      ],
    );
    requests = [request, ...requests];
    return request;
  }

  @override
  Future<ChangeRequest> withdraw(String id) async {
    withdrawn.add(id);
    final r = requests.firstWhere((r) => r.id == id);
    final out = ChangeRequest(
      id: id,
      status: RequestStatus.withdrawn,
      createdAt: r.createdAt,
      changes: [
        for (final c in r.changes)
          ChangeItem(
            field: c.field,
            before: c.before,
            after: c.after,
            status: c.status == ChangeStatus.pending
                ? ChangeStatus.withdrawn
                : c.status,
            reason: c.reason,
          ),
      ],
    );
    requests = [for (final x in requests) x.id == id ? out : x];
    return out;
  }

  @override
  Future<EmailCodeSent> requestEmailCode(String email) async {
    if (email == 'taken@example.com') {
      throw const ProfileRejected('email_in_use', field: 'email');
    }
    codeRequests.add(email);
    return const EmailCodeSent(maskedDestination: 'n•••@example.com');
  }

  @override
  Future<ProfileData> confirmEmailCode(String email, String code) async {
    if (code != validCode) {
      throw const ProfileRejected('invalid_code', field: 'email');
    }
    emailChanges.add(email);
    return profileData;
  }

  @override
  Future<ProfileData> removePhoto() async {
    photoRemovals++;
    return profileData;
  }

  @override
  Future<ProfileData> setLeaderMayContact(bool value) async {
    leaderSwitches.add(value);
    return profileData = profileData.copyWith(leaderMayContact: value);
  }

  @override
  Future<MembershipCard> card() async {
    if (cardFails || cardData == null) throw Exception('offline');
    return cardData!;
  }

  @override
  Future<MembershipCard> reissueCard() async {
    reissues++;
    return cardData = aCard(
      qr: 'https://x/contacts/profile/card/NEW$reissues/',
    );
  }

  @override
  Future<Uint8List?> photoBytes(String url) async => null;

  @override
  Future<ActivityPage> activity({ActivityKind? kind, String? before}) async =>
      ActivityPage(activityByKind[kind] ?? const []);

  @override
  Future<ActivityItem> activityDetail(String source, String id) async {
    final item = details['$source:$id'];
    if (item == null) throw const ProfileNotFound();
    return item;
  }

  @override
  Future<void> hideActivity(String source, String id) async {
    if (source != 'practice' && source != 'learning' && source != 'level') {
      throw const ProfileRejected('not_hideable');
    }
    hidden.add('$source:$id');
  }

  @override
  Future<void> unhideActivity(String source, String id) async =>
      unhidden.add('$source:$id');
}

class FakeCentres extends CentreRepository {
  FakeCentres() : super(Dio());

  @override
  Future<CentreList> centres({LatLng? origin}) async => const CentreList(
    centres: [
      Centre(id: '1', name: 'Accra Centre', city: 'Accra', area: 'East Legon'),
      Centre(id: '2', name: 'Tema Centre', city: 'Tema', area: 'Community 9'),
      Centre(id: '3', name: 'Kumasi Centre', city: 'Kumasi', area: 'Adum'),
    ],
  );
}

class FakePicker implements ProfilePhotoPicker {
  Uint8List? next = Uint8List.fromList(List.filled(16, 7));
  final List<PhotoSource> asked = [];

  @override
  Future<Uint8List?> pick(PhotoSource source) async {
    asked.add(source);
    return next;
  }
}

class FakeBrightness implements CardBrightness {
  int raised = 0;
  int restored = 0;

  @override
  Future<void> raise() async => raised++;

  @override
  Future<void> restore() async => restored++;
}

class MemoryCardCache implements MembershipCardCache {
  MembershipCard? saved;
  int writes = 0;

  @override
  Future<MembershipCard?> read() async => saved;

  @override
  Future<void> write(MembershipCard card) async {
    writes++;
    saved = card;
  }

  @override
  Future<void> clear() async => saved = null;
}

late FakeProfileRepository pfRepo;
late FakePicker picker;
late FakeBrightness brightness;
late MemoryCardCache cardCache;
List<DownloadRecord> downloads = [];

void resetProfile() {
  pfRepo = FakeProfileRepository();
  picker = FakePicker();
  brightness = FakeBrightness();
  cardCache = MemoryCardCache();
  downloads = [];
}

Widget profileApp(
  String location, {
  bool loggedIn = true,
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
}) {
  final router = GoRouter(
    initialLocation: location,
    routes: [
      ...profileRoutes,
      for (final path in [
        '/home',
        '/login',
        '/centres',
        '/centres/:id',
        '/lessons/downloads',
        '/give/mine/gifts/:id',
        '/practice/:slug',
        '/shop/orders/:ref',
      ])
        GoRoute(
          path: path,
          builder: (_, s) => Scaffold(body: Text('stub ${s.uri}')),
        ),
    ],
  );
  return ProviderScope(
    overrides: [
      profileRepositoryProvider.overrideWithValue(pfRepo),
      centreRepositoryProvider.overrideWithValue(FakeCentres()),
      profilePhotoPickerProvider.overrideWithValue(picker),
      cardBrightnessProvider.overrideWithValue(brightness),
      membershipCardCacheProvider.overrideWithValue(cardCache),
      activityDownloadsProvider.overrideWithValue(downloads),
      profileClockProvider.overrideWithValue(() => profileNow),
      isLoggedInProvider.overrideWith((ref) => loggedIn),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      locale: const Locale('en'),
      builder: (context, child) => Directionality(
        textDirection: direction,
        child: MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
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

void phoneSize(WidgetTester tester, {double width = 390, double height = 900}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> openProfile(
  WidgetTester tester,
  String location, {
  bool loggedIn = true,
}) async {
  phoneSize(tester);
  await tester.pumpWidget(profileApp(location, loggedIn: loggedIn));
  await tester.pumpAndSettle();
}

Future<void> seeIt(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  await seeIt(tester, f);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

/// Scrolls the main list end to end and fails on the first layout error.
Future<void> expectNoOverflow(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  final scrollables = find.byType(Scrollable);
  if (scrollables.evaluate().isEmpty) return;
  for (var i = 0; i < 10; i++) {
    await tester.drag(
      scrollables.last,
      const Offset(0, -300),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }
}
