import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart' show Member;

import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/groups/group_models.dart';
import 'package:jcf_mobile/features/groups/group_routes.dart';
import 'package:jcf_mobile/features/testimonies/testimony_models.dart';
import 'package:jcf_mobile/features/testimonies/testimony_routes.dart';
import 'package:jcf_mobile/features/volunteer/volunteer_models.dart';
import 'package:jcf_mobile/features/volunteer/volunteer_routes.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

import 'events_fakes.dart';

/// Fakes and harness for groups, volunteering and testimonies
/// (designs 15–17): no network, no plugin, a fixed clock.

/// Thursday 3 December 2026, 9:00.
final communityNow = DateTime(2026, 12, 3, 9);

const ama = Member(
  id: '7',
  fullName: 'Ama Owusu',
  email: 'ama@example.com',
  phone: '',
  isMember: true,
  isStudent: false,
  centre: 'Accra Centre',
);

// ---------------------------------------------------------------------------
// Groups
// ---------------------------------------------------------------------------

Group aGroup({
  int id = 1,
  String name = 'Awareness Study Circle',
  GroupKind kind = GroupKind.study,
  String centre = 'Accra Centre',
  bool online = false,
  int? weekday = 3,
  DateTime? next,
  int? capacity = 20,
  int members = 16,
  GroupStatus status = GroupStatus.none,
  GroupRequest? request,
  bool watching = false,
  String whatsapp = '',
  GroupNote? note,
  List<Group> similar = const [],
}) {
  final full = capacity != null && members >= capacity;
  return Group(
    id: '$id',
    name: name,
    description: 'A small circle that reads one teaching each week.',
    kind: kind,
    centreId: online ? null : '1',
    centreName: online ? '' : centre,
    isOnline: online,
    location: 'library room',
    weekday: weekday,
    nextMeeting: next ?? DateTime(2026, 12, 9, 17, 30),
    nextMeetingEnd: (next ?? DateTime(2026, 12, 9, 17, 30)).add(
      const Duration(hours: 1),
    ),
    leaderName: 'Sister Ama Owusu',
    capacity: capacity,
    memberCount: members,
    placesLeft: capacity == null
        ? null
        : (capacity - members).clamp(0, capacity),
    isFull: full,
    status: status,
    request: request,
    watching: watching,
    memberSince: status == GroupStatus.approved ? DateTime(2026, 9, 1) : null,
    whatsappLink: status == GroupStatus.approved ? whatsapp : '',
    latestNote: status == GroupStatus.approved ? note : null,
    similar: similar,
  );
}

class FakeGroupsRepository extends GroupsRepository {
  FakeGroupsRepository() : super(Dio());

  final groups = <String, Group>{};
  final joins = <(String, String)>[];
  final withdrawn = <String>[];
  final left = <String>[];
  final watched = <(String, bool)>[];
  String? refuseJoin;
  List<GroupMember> roster = const [];

  void put(Group g) => groups[g.id] = g;

  Group _get(String id) => groups[id] ?? (throw const GroupNotFound());

  @override
  Future<List<Group>> list() async => groups.values.toList();

  @override
  Future<MyGroups> mine() async => MyGroups(
    groups: [
      for (final g in groups.values)
        if (g.status == GroupStatus.approved) g,
    ],
    requests: [
      for (final g in groups.values)
        if (g.status == GroupStatus.pending || g.status == GroupStatus.declined)
          g,
    ],
  );

  @override
  Future<Group> detail(String id) async => _get(id);

  @override
  Future<Group> join(String id, {String message = ''}) async {
    final g = _get(id);
    if (refuseJoin != null) throw GroupRejected(refuseJoin!);
    if (g.isFull) throw const GroupRejected('full');
    joins.add((id, message));
    return groups[id] = g.copyWith(
      status: GroupStatus.pending,
      request: GroupRequest(
        status: GroupStatus.pending,
        message: message,
        requestedAt: communityNow,
      ),
    );
  }

  @override
  Future<Group> withdraw(String id) async {
    withdrawn.add(id);
    return groups[id] = _get(
      id,
    ).copyWith(status: GroupStatus.none, clearRequest: true);
  }

  @override
  Future<Group> leave(String id) async {
    left.add(id);
    final g = _get(id);
    return groups[id] = g.copyWith(
      status: GroupStatus.none,
      clearRequest: true,
      memberCount: g.memberCount - 1,
    );
  }

  @override
  Future<Group> watch(String id, {required bool on}) async {
    watched.add((id, on));
    return groups[id] = _get(id).copyWith(watching: on);
  }

  @override
  Future<List<GroupMember>> members(String id) async {
    if (_get(id).status != GroupStatus.approved) throw const GroupNotFound();
    return roster;
  }
}

// ---------------------------------------------------------------------------
// Volunteering
// ---------------------------------------------------------------------------

VolShift shift({
  required int id,
  required DateTime start,
  int? capacity = 8,
  int taken = 0,
  String transport = '',
  int? mySignupId,
  SignupStatus? myStatus,
}) => VolShift(
  id: '$id',
  startsAt: start,
  endsAt: start.add(const Duration(hours: 5)),
  capacity: capacity,
  placesLeft: capacity == null ? null : capacity - taken,
  isFull: capacity != null && taken >= capacity,
  note: 'Planting the new tomato beds.',
  meetingPoint: 'East Legon, Accra Centre gate',
  transportNote: transport,
  mySignupId: mySignupId?.toString(),
  myStatus: myStatus,
);

VolOpportunity farm({
  int id = 3,
  bool needsApproval = false,
  List<VolShift>? shifts,
  String title = 'Farm days at Aburi',
}) => VolOpportunity(
  id: '$id',
  title: title,
  description: 'Help plant, weed and harvest.',
  category: VolCategory.farm,
  location: 'Aburi Retreat House farm',
  commitment: 'Half a day, usually Saturdays',
  needsApproval: needsApproval,
  minAge: 14,
  bring: const ['Hat', 'Water bottle'],
  coordinatorName: 'Sister Esi Boateng',
  coordinatorRole: 'Farm coordinator',
  coordinatorPhone: '+233244000000',
  openShifts: 3,
  placesNeeded: 6,
  offersTransport: true,
  shifts:
      shifts ??
      [
        shift(
          id: 31,
          start: DateTime(2026, 12, 5, 7),
          transport: 'Bus leaves East Legon at 6:00 AM',
        ),
        shift(id: 32, start: DateTime(2026, 12, 12, 7), capacity: 4),
        shift(id: 33, start: DateTime(2026, 12, 19, 7), capacity: 6, taken: 6),
      ],
);

class FakeVolunteerRepository extends VolunteerRepository {
  FakeVolunteerRepository() : super(Dio());

  final opportunities_ = <String, VolOpportunity>{};
  final signups = <String, VolSignup>{};
  final signUps = <(String, List<String>, bool)>[];
  final cancelled = <String>[];
  final logged = <(String, DateTime, double, String)>[];
  HoursYear hoursYear = HoursYear(year: 2026, years: const [2026]);
  int _next = 500;

  void put(VolOpportunity o) => opportunities_[o.id] = o;

  @override
  Future<VolHome> home() async {
    final upcoming =
        signups.values
            .where(
              (s) => s.status.active && s.shift.startsAt.isAfter(communityNow),
            )
            .toList()
          ..sort((a, b) => a.shift.startsAt.compareTo(b.shift.startsAt));
    return VolHome(
      year: 2026,
      yearHours: hoursYear.total,
      nextShift: upcoming.firstOrNull,
      soon: opportunities_.values.toList(),
    );
  }

  @override
  Future<List<VolOpportunity>> opportunities({VolCategory? category}) async => [
    for (final o in opportunities_.values)
      if (category == null || o.category == category) o,
  ];

  @override
  Future<VolOpportunity> opportunity(String id) async =>
      opportunities_[id] ?? (throw const VolunteerNotFound());

  @override
  Future<List<VolSignup>> signUp(
    String opportunityId,
    List<String> shiftIds, {
    bool needsTransport = false,
  }) async {
    final o = await opportunity(opportunityId);
    for (final id in shiftIds) {
      final s = o.shifts.firstWhere((s) => s.id == id);
      if (s.isFull) throw const VolunteerRejected('full');
    }
    signUps.add((opportunityId, shiftIds, needsTransport));
    final status = o.needsApproval
        ? SignupStatus.pending
        : SignupStatus.confirmed;
    return [
      for (final id in shiftIds)
        signups['$_next'] = VolSignup(
          id: '${_next++}',
          status: status,
          shift: o.shifts.firstWhere((s) => s.id == id),
          opportunity: o,
          needsTransport: needsTransport,
          canCancel: true,
        ),
    ];
  }

  @override
  Future<List<VolSignup>> shifts({ShiftsWhen? when}) async => [
    for (final s in signups.values)
      if (when == null ||
          (when == ShiftsWhen.upcoming) ==
              s.shift.startsAt.isAfter(communityNow))
        if (when != ShiftsWhen.upcoming || s.status != SignupStatus.cancelled)
          s,
  ];

  @override
  Future<VolSignup> shift(String id) async =>
      signups[id] ?? (throw const VolunteerNotFound());

  @override
  Future<VolSignup> cancel(String id) async {
    cancelled.add(id);
    return signups[id] = (await shift(
      id,
    )).copyWith(status: SignupStatus.cancelled, canCancel: false);
  }

  @override
  Future<HoursYear> hours({int? year}) async => hoursYear;

  @override
  Future<HoursEntry> logHours({
    required String title,
    required DateTime date,
    required double hours,
    String note = '',
  }) async {
    logged.add((title, date, hours, note));
    return HoursEntry(id: '900', title: title, date: date, hours: hours);
  }
}

// ---------------------------------------------------------------------------
// Testimonies
// ---------------------------------------------------------------------------

Testimony testimony({
  int id = 1,
  String title = 'I stopped waking at 3 AM',
  String body =
      'For two years I woke every night at three.\nAfter the April retreat I kept up the evening sitting.',
  TestimonyTheme theme = TestimonyTheme.peace,
  String? author = 'Abena K.',
  String centre = 'Kumasi Centre',
  bool healthNote = false,
  TestimonyStatus status = TestimonyStatus.published,
  NameDisplay nameDisplay = NameDisplay.short,
  String suggested = '',
  String editorNote = '',
  String declineReason = '',
  bool website = false,
}) => Testimony(
  id: '$id',
  title: title,
  body: body,
  theme: theme,
  authorName: author,
  centre: centre,
  publishedAt: DateTime(2026, 11, 12),
  healthNote: healthNote,
  status: status,
  nameDisplay: nameDisplay,
  websiteConsent: website,
  submittedAt: DateTime(2026, 12, 1),
  suggestedBody: suggested,
  editorNote: editorNote,
  declineReason: declineReason,
  canWithdraw:
      status != TestimonyStatus.withdrawn && status != TestimonyStatus.declined,
);

class FakeTestimoniesRepository extends TestimoniesRepository {
  FakeTestimoniesRepository() : super(Dio());

  final published = <String, Testimony>{};
  final mineById = <String, Testimony>{};
  final submitted = <TestimonyDraft>[];
  final approved = <String>[];
  final kept = <String>[];
  final withdrawn = <String>[];

  @override
  Future<List<Testimony>> feed({TestimonyTheme? theme}) async => [
    for (final x in published.values)
      if (theme == null || x.theme == theme) x,
  ];

  @override
  Future<Testimony> detail(String id) async =>
      published[id] ?? (throw const TestimonyNotFound());

  @override
  Future<Testimony> submit(TestimonyDraft draft) async {
    submitted.add(draft);
    final x = testimony(
      id: 77,
      title: draft.title,
      body: draft.body,
      status: TestimonyStatus.submitted,
      nameDisplay: draft.nameDisplay,
    );
    return mineById['77'] = x;
  }

  @override
  Future<List<Testimony>> mine() async => mineById.values.toList();

  @override
  Future<Testimony> myOne(String id) async =>
      mineById[id] ?? (throw const TestimonyNotFound());

  @override
  Future<Testimony> approveEdit(String id) async {
    approved.add(id);
    final x = await myOne(id);
    return mineById[id] = testimony(
      id: int.parse(id),
      title: x.title,
      body: x.suggestedBody,
      status: TestimonyStatus.published,
    );
  }

  @override
  Future<Testimony> keepOriginal(String id) async {
    kept.add(id);
    final x = await myOne(id);
    return mineById[id] = testimony(
      id: int.parse(id),
      title: x.title,
      body: x.body,
      status: TestimonyStatus.inReview,
    );
  }

  @override
  Future<Testimony> withdraw(String id) async {
    withdrawn.add(id);
    final x = await myOne(id);
    return mineById[id] = testimony(
      id: int.parse(id),
      title: x.title,
      body: x.body,
      status: TestimonyStatus.withdrawn,
    );
  }
}

class MemoryTestimonyDraftStore implements TestimonyDraftStore {
  TestimonyDraft? saved;

  @override
  Future<TestimonyDraft?> read() async => saved;

  @override
  Future<void> write(TestimonyDraft draft) async => saved = draft;

  @override
  Future<void> clear() async => saved = null;
}

// ---------------------------------------------------------------------------
// Harness
// ---------------------------------------------------------------------------

late FakeGroupsRepository groupsRepo;
late FakeVolunteerRepository volRepo;
late FakeTestimoniesRepository tmRepo;
late MemoryTestimonyDraftStore tmDrafts;
late EventDevice device;

void resetCommunity() {
  groupsRepo = FakeGroupsRepository();
  volRepo = FakeVolunteerRepository();
  tmRepo = FakeTestimoniesRepository();
  tmDrafts = MemoryTestimonyDraftStore();
  device = EventDevice(now: communityNow);
}

Widget communityApp(
  String location, {
  bool loggedIn = true,
  Member? member = ama,
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
}) {
  final router = GoRouter(
    initialLocation: location,
    routes: [
      ...groupRoutes,
      ...volunteerRoutes,
      ...testimonyRoutes,
      for (final path in ['/home', '/login'])
        GoRoute(path: path, builder: (_, s) => Text('stub ${s.uri}')),
    ],
  );
  return ProviderScope(
    overrides: [
      ...device.overrides,
      groupsRepositoryProvider.overrideWithValue(groupsRepo),
      volunteerRepositoryProvider.overrideWithValue(volRepo),
      testimoniesRepositoryProvider.overrideWithValue(tmRepo),
      testimonyDraftStoreProvider.overrideWithValue(tmDrafts),
      isLoggedInProvider.overrideWith((ref) => loggedIn),
      communityMemberProvider.overrideWithValue(loggedIn ? member : null),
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

Future<void> openAt(
  WidgetTester tester,
  String location, {
  bool loggedIn = true,
}) async {
  phoneSize(tester);
  await tester.pumpWidget(communityApp(location, loggedIn: loggedIn));
  await tester.pumpAndSettle();
}

/// Scrolls the page until [finder] is built and on screen.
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

Future<void> tapIt(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  await seeIt(tester, f);
  await tester.tap(f);
  await tester.pumpAndSettle();
}
