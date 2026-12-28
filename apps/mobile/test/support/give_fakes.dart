import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart' show Member;

import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/donations/give_models.dart';
import 'package:jcf_mobile/features/donations/give_repository.dart';
import 'package:jcf_mobile/features/donations/give_routes.dart';
import 'package:jcf_mobile/features/payments/payment_models.dart';
import 'package:jcf_mobile/features/payments/payment_services.dart';
import 'package:jcf_mobile/features/programs/registration_services.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

/// Fakes and harness for giving (design 18): no network, no plugin, the
/// shared checkout's web view and clock faked, a fixed "today".

/// Thursday 3 December 2026.
final giveToday = DateTime(2026, 12, 3, 9);

const giver = Member(
  id: '7',
  fullName: 'Ama Owusu',
  email: 'ama@example.com',
  phone: '',
  isMember: true,
  isStudent: false,
  centre: 'Accra Centre',
);

GiveCause retreat({bool detail = true}) => GiveCause(
  id: '1',
  slug: 'aburi-retreat-house',
  title: 'Aburi Retreat House',
  description: 'Twelve new guest rooms.',
  category: 'Building',
  hasGoal: true,
  goalAmount: 150000,
  raisedAmount: 93400,
  progressPercent: 62,
  giversCount: 412,
  content: detail
      ? 'Twelve new guest rooms and a covered meditation hall.'
      : '',
  latestUpdate: detail
      ? CauseNews(
          body: 'The roof is on the east wing.',
          postedAt: DateTime(2026, 11, 20),
        )
      : null,
  suggestedAmounts: const [50, 100, 200, 500, 1000],
  amountImpacts: const [
    AmountImpact(200, 'covers one night’s bedding for a retreat guest'),
  ],
);

const children = GiveCause(
  id: '2',
  slug: 'childrens-programme',
  title: 'Children’s programme',
  category: 'Outreach',
  impactStatement: '80 children every Saturday',
);

const partnerPlan = GivePlan(
  id: '2',
  name: 'Partner',
  amount: 200,
  description: 'Feeds the retreat kitchen for a day',
  highlighted: true,
);

MonthlyGift activeMonthly({MonthlyStatus status = MonthlyStatus.active}) =>
    MonthlyGift(
      id: '5',
      status: status,
      amount: 200,
      dayOfMonth: 3,
      nextChargeDate: DateTime(2027, 1, 3),
      pausedUntil: status == MonthlyStatus.paused ? DateTime(2027, 3, 3) : null,
      cardBrand: 'visa',
      cardLast4: '2290',
      since: DateTime(2026, 3, 3),
      giftsCount: 10,
      giftsTotal: 2000,
    );

Gift aGift({
  String id = '301',
  double amount = 200,
  DateTime? at,
  GiftStatus status = GiftStatus.completed,
  bool office = false,
  bool monthly = false,
  String cause = 'Aburi Retreat House',
  String channel = 'mobile_money',
  String centre = '',
}) => Gift(
  id: id,
  amount: amount,
  donatedAt: at ?? DateTime(2026, 12, 3, 16, 12),
  status: status,
  recordedByOffice: office,
  method: office ? 'cash' : 'online',
  channel: office ? '' : channel,
  last4: office ? '' : '4417',
  centre: centre,
  causeId: cause.isEmpty ? null : '1',
  causeTitle: cause,
  monthly: monthly,
  receiptNumber: 'DR-2026-00$id',
  paystackReference: 'T581•••204',
  shownAs: 'Ama Owusu',
);

class FakeGiveRepository extends GiveRepository {
  FakeGiveRepository() : super(Dio());

  // The screens' PDF and card buttons are still tested with the fake.
  @override
  bool get canDownloadPdf => true;

  @override
  bool get canChangeCard => true;

  GiveCause? featured = retreat(detail: false);
  List<GiveCause> causeList = [retreat(detail: false), children];
  List<PaymentStatus> statuses = const [
    PaymentStatus(state: PaymentState.confirmed, amount: 200),
  ];
  GiveOutcome outcome = const GiveOutcome(
    donationId: '301',
    receiptNumber: 'DR-2026-00318',
    causeTitle: 'Aburi Retreat House',
    hasGoal: true,
    raisedAmount: 93600,
    goalAmount: 150000,
    progressPercent: 63,
    donorName: 'Kofi Asante',
  );
  MonthlyGift? mine;
  bool monthlyStarts = true;
  List<Gift> gifts = [
    aGift(),
    aGift(
      id: '290',
      at: DateTime(2026, 11, 3),
      monthly: true,
      cause: '',
      channel: 'card',
    ),
    aGift(
      id: '291',
      amount: 300,
      at: DateTime(2026, 11, 15),
      office: true,
      cause: 'Children’s programme',
      centre: 'Accra Centre',
    ),
    aGift(
      id: '292',
      amount: 100,
      at: DateTime(2026, 11, 1),
      status: GiftStatus.refunded,
      channel: 'card',
    ),
  ];

  final givesStarted = <(GiveDraft, PaymentChannel)>[];
  final monthlyStarted = <GiveDraft>[];
  final updates = <String>[];
  final historyAsked = <(int?, String)>[];
  final pdfs = <String>[];
  final emailed = <int>[];
  int statusChecks = 0;

  @override
  Future<GiveHome> home() async => GiveHome(
    featured: featured,
    causes: causeList,
    causesCount: causeList.length,
  );

  @override
  Future<GiveCauses> causes({String category = ''}) async => GiveCauses(
    results: [
      for (final c in causeList)
        if (category.isEmpty || c.category.toLowerCase() == category) c,
    ],
    categories: const [
      CauseCategoryChip('building', 'Building'),
      CauseCategoryChip('outreach', 'Outreach'),
    ],
  );

  @override
  Future<GiveCause> cause(String slug) async =>
      slug == children.slug ? children : retreat();

  @override
  Future<GivePlans> plans() async => const GivePlans(
    plans: [
      GivePlan(id: '1', name: 'Friend', amount: 50, description: 'Lights on'),
      partnerPlan,
      GivePlan(id: '3', name: 'Pillar', amount: 500, description: 'Streams'),
    ],
  );

  @override
  Future<PaymentCheckout> startGift(
    GiveDraft draft,
    PaymentChannel channel,
  ) async {
    givesStarted.add((draft, channel));
    return PaymentCheckout(
      authorizationUrl: 'https://checkout.paystack.com/g${givesStarted.length}',
      reference: 'PSK${givesStarted.length}',
      callbackUrl: 'https://api.example.com/payments/return/',
    );
  }

  PaymentStatus _next() {
    final i = statusChecks++;
    return statuses[i < statuses.length ? i : statuses.length - 1];
  }

  @override
  Future<(PaymentStatus, GiveOutcome)> giftStatus(String reference) async =>
      (_next(), outcome);

  @override
  Future<MonthlyGift?> monthly() async => mine;

  @override
  Future<PaymentCheckout> startMonthly(GiveDraft draft) async {
    monthlyStarted.add(draft);
    return const PaymentCheckout(
      authorizationUrl: 'https://checkout.paystack.com/m1',
      reference: 'JCF-M-1',
    );
  }

  @override
  Future<(PaymentStatus, GiveOutcome)> monthlyStatus(String reference) async =>
      (
        _next(),
        GiveOutcome(
          donationId: '400',
          receiptNumber: 'DR-2026-00400',
          monthly: activeMonthly(),
          monthlyStarted: monthlyStarts,
        ),
      );

  @override
  Future<MonthlyGift> updateMonthly(
    String id, {
    double? amount,
    int? day,
    bool changeCause = false,
    String? causeId,
  }) async {
    updates.add(
      [
        if (amount != null) 'amount=${amount.round()}',
        if (day != null) 'day=$day',
        if (changeCause) 'cause=$causeId',
      ].join(','),
    );
    return mine!;
  }

  @override
  Future<MonthlyGift> pauseMonthly(String id, int months) async {
    updates.add('pause=$months');
    return mine = activeMonthly(status: MonthlyStatus.paused);
  }

  @override
  Future<MonthlyGift> resumeMonthly(String id) async {
    updates.add('resume');
    return mine = activeMonthly();
  }

  @override
  Future<MonthlyGift> cancelMonthly(String id, {String reason = ''}) async {
    updates.add('cancel=$reason');
    final cancelled = MonthlyGift(
      id: id,
      status: MonthlyStatus.cancelled,
      amount: 200,
      dayOfMonth: 3,
    );
    mine = null;
    return cancelled;
  }

  @override
  Future<String> cardLink(String id) async => 'https://paystack.com/manage/x';

  @override
  Future<GivingSummary> summary({int? year}) async => GivingSummary(
    year: year ?? 2026,
    total: 3150,
    count: 14,
    causesCount: 3,
    isFinal: (year ?? 2026) < 2026,
    years: const [2026, 2025],
    name: 'Ama Owusu',
    recent: gifts.take(3).toList(),
    monthly: mine,
    byCause: const [
      GivingGroup(
        key: 'monthly',
        kind: 'monthly',
        label: 'Monthly partnership',
        amount: 2000,
        count: 10,
      ),
      GivingGroup(
        key: 'cause-1',
        kind: 'cause',
        label: 'Aburi Retreat House',
        amount: 600,
        count: 1,
      ),
      GivingGroup(
        key: 'live',
        kind: 'live',
        label: 'Live giving',
        amount: 250,
        count: 1,
      ),
    ],
  );

  @override
  Future<GivingHistory> history({int? year, String cause = ''}) async {
    historyAsked.add((year, cause));
    final rows = cause == '2'
        ? gifts.where((g) => g.causeTitle == 'Children’s programme').toList()
        : year == 2025
        ? <Gift>[aGift(id: '100', amount: 50, at: DateTime(2025, 6, 1))]
        : gifts;
    return GivingHistory(
      year: year ?? 2026,
      years: const [2026, 2025],
      causes: const [
        GivingGroup(
          key: 'cause-1',
          kind: 'cause',
          label: 'Aburi Retreat House',
        ),
        GivingGroup(
          key: 'cause-2',
          kind: 'cause',
          label: 'Children’s programme',
        ),
        GivingGroup(key: 'monthly', kind: 'monthly', label: 'Monthly'),
      ],
      results: rows,
    );
  }

  @override
  Future<Gift> gift(String id) async => gifts.firstWhere((g) => g.id == id);

  @override
  Future<Gift> receiptByReference(String reference) async => aGift(id: '318');

  @override
  Future<Uint8List> giftReceiptPdf(String id) async {
    pdfs.add('gift-$id');
    return Uint8List.fromList([37, 80, 68, 70]);
  }

  @override
  Future<Uint8List> referenceReceiptPdf(String reference) async {
    pdfs.add('ref-$reference');
    return Uint8List.fromList([37, 80, 68, 70]);
  }

  @override
  Future<Uint8List> summaryPdf(int year) async {
    pdfs.add('summary-$year');
    return Uint8List.fromList([37, 80, 68, 70]);
  }

  @override
  Future<String> emailSummary(int year) async {
    emailed.add(year);
    return 'ama@example.com';
  }
}

class FakeGiveCheckout implements CheckoutBrowser {
  CheckoutResult result = CheckoutResult.returned;
  final opened = <String>[];

  @override
  Future<CheckoutResult> open(
    BuildContext context,
    PaymentCheckout checkout,
  ) async {
    opened.add(checkout.authorizationUrl);
    return result;
  }
}

class InstantGiveClock implements PaymentClock {
  @override
  Future<void> wait(Duration duration) async {}
}

class FakeReceiptSharing implements ReceiptSharing {
  final texts = <String>[];
  final files = <String>[];

  @override
  Future<bool> sharePdf(Uint8List bytes, String fileName) async {
    files.add(fileName);
    return true;
  }

  @override
  Future<bool> shareText(String text) async {
    texts.add(text);
    return true;
  }
}

class _FakeAuth extends AuthController {
  _FakeAuth(this.member);

  final Member? member;

  @override
  Future<Member?> build() async => member;
}

late FakeGiveRepository giveRepo;
late FakeGiveCheckout giveCheckout;
late FakeReceiptSharing giveSharing;
late List<String> openedLinks;

void resetGive() {
  giveRepo = FakeGiveRepository();
  giveCheckout = FakeGiveCheckout();
  giveSharing = FakeReceiptSharing();
  openedLinks = [];
}

Widget giveApp(
  String location, {
  bool loggedIn = true,
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
}) {
  final router = GoRouter(
    initialLocation: location,
    routes: [
      ...giveRoutes,
      for (final path in ['/home', '/login'])
        GoRoute(path: path, builder: (_, s) => Text('stub ${s.uri}')),
    ],
  );
  return ProviderScope(
    overrides: [
      giveRepositoryProvider.overrideWithValue(giveRepo),
      checkoutBrowserProvider.overrideWithValue(giveCheckout),
      paymentClockProvider.overrideWithValue(InstantGiveClock()),
      receiptSharingProvider.overrideWithValue(giveSharing),
      giveTodayProvider.overrideWithValue(() => giveToday),
      giveLinkOpenerProvider.overrideWithValue((url) async {
        openedLinks.add(url);
        return true;
      }),
      authControllerProvider.overrideWith(
        () => _FakeAuth(loggedIn ? giver : null),
      ),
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

void givePhone(WidgetTester tester, {double width = 390, double height = 900}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> openGive(
  WidgetTester tester,
  String location, {
  bool loggedIn = true,
}) async {
  givePhone(tester);
  await tester.pumpWidget(giveApp(location, loggedIn: loggedIn));
  await tester.pumpAndSettle();
}

Future<void> seeGive(WidgetTester tester, Finder finder) async {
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

Future<void> tapGive(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  await seeGive(tester, f);
  await tester.tap(f);
  await tester.pumpAndSettle();
}
