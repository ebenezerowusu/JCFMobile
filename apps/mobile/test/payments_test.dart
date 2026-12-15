import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';

import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/payments/checkout_screen.dart';
import 'package:jcf_mobile/features/payments/payment_models.dart';
import 'package:jcf_mobile/features/payments/payment_services.dart';
import 'package:jcf_mobile/features/programs/programs_repository.dart';
import 'package:jcf_mobile/features/programs/registration_models.dart';
import 'package:jcf_mobile/features/programs/registration_payment.dart';
import 'package:jcf_mobile/features/programs/registration_routes.dart';
import 'package:jcf_mobile/features/programs/registration_services.dart';
import 'package:jcf_mobile/features/programs/registration_widgets.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

/// The in-app checkout (designs 7.17–7.22): method, Paystack's page in a
/// web view, processing, success, failure and the confirmation.

const _ref = 'JCF-2026-00142';

String _day(int fromToday) {
  final now = DateTime.now();
  final d = DateTime(now.year, now.month, now.day + fromToday);
  return '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

String _inHours(int hours) =>
    DateTime.now().toUtc().add(Duration(hours: hours)).toIso8601String();

Map<String, dynamic> _detail({
  String status = 'pending',
  String beforeYouGo = 'Bring a shawl and a water bottle.',
}) {
  final confirmed = status == 'confirmed';
  return {
    'id': 142,
    'reference': _ref,
    'status': status,
    'program': {
      'id': 1,
      'slug': 'harmattan-2026',
      'title': 'Harmattan Silent Retreat',
      'starts_on': _day(3),
      'ends_on': _day(4),
      'venue_name': 'Aburi Retreat House',
      'venue_address': 'Aburi, Eastern Region',
      'location': 'Aburi',
      'latitude': null,
      'longitude': null,
      'image_url': '',
      'free_cancellation_until': null,
      'before_you_go': beforeYouGo,
    },
    'quantity': 3,
    'amount': '4110.00',
    'currency': 'GHS',
    'tier_name': 'Twin room',
    'expires_at': confirmed ? null : _inHours(20),
    'created_at': '2026-12-01T10:00:00Z',
    'confirmed_at': null,
    'receipt_number': confirmed ? 'R-2026-01873' : '',
    'attended': false,
    'participants': [
      for (final (i, name) in [
        'Ama Mensah',
        'Kofi Mensah',
        'Esi Mensah',
      ].indexed)
        {
          'position': i + 1,
          'full_name': name,
          'age_group': 'adult',
          'code': '$_ref-${i + 1}',
          'addons': <String>[],
          'checked_in_at': null,
        },
    ],
    'rooms': {'tier_name': 'Twin room', 'beds_per_room': 2, 'count': 2},
    'price_lines': [
      {'label': 'Programme fee', 'quantity': 3, 'amount': '4110.00'},
    ],
    'payment': confirmed
        ? {
            'paid_at': '2026-12-03T10:42:00Z',
            'amount_paid': '4110.00',
            'channel': 'mobile_money',
            'brand': 'MTN',
            'last4': '0824',
          }
        : null,
    'receipt': confirmed ? {'number': 'R-2026-01873', 'pdf_path': 'x'} : null,
    'cancel_rule': 'allowed',
    'qr_url': '',
  };
}

Map<String, dynamic> _status(
  String state, {
  String channel = 'mobile_money',
  bool noMoneyTaken = false,
  String failureMessage = '',
}) => {
  'reference': _ref,
  'state': state,
  'status': state == 'confirmed' ? 'confirmed' : 'pending',
  'reason': state == 'failed' ? 'failed' : '',
  'failure_message': failureMessage,
  'no_money_taken': noMoneyTaken,
  'channel': channel,
  'amount': '4110.00',
  'currency': 'GHS',
  'expires_at': _inHours(20),
  'hold_active': state == 'pending' || state == 'failed',
  'receipt_number': state == 'confirmed' ? 'R-2026-01873' : '',
  'paystack_reference': 'T581•••204',
  'payment': state == 'confirmed'
      ? {'channel': channel, 'brand': 'MTN', 'last4': '0824'}
      : null,
};

// ---------------------------------------------------------------------------
// Fakes
// ---------------------------------------------------------------------------

class _FakeAuth extends AuthController {
  @override
  Future<Member?> build() async => const Member(
    id: '3',
    fullName: 'Ama Mensah',
    email: 'ama@example.com',
    phone: '+233200000003',
    isMember: true,
    isStudent: false,
  );
}

class FakeRepo extends ProgramsRepository {
  FakeRepo() : super(Dio());

  Map<String, dynamic> detailJson = _detail();
  final channels = <PaymentChannel?>[];
  final statuses = <Map<String, dynamic>>[];
  int statusCalls = 0;
  Object? initError;
  final cancelled = <String>[];

  @override
  Future<RegistrationDetail> registration(String reference) async =>
      RegistrationDetail.fromJson(detailJson);

  @override
  Future<PaymentCheckout> initializePayment(
    String reference, {
    PaymentChannel? channel,
  }) async {
    channels.add(channel);
    if (initError != null) throw initError!;
    return const PaymentCheckout(
      authorizationUrl: 'https://checkout.paystack.com/abc',
      reference: 'PSK-1',
      callbackUrl: 'https://api.example.org/api/mobile/v1/payments/return/',
    );
  }

  /// The next queued answer; the last one repeats.
  @override
  Future<PaymentStatus> paymentStatus(String reference) async {
    statusCalls++;
    final json = statuses.length > 1
        ? statuses.removeAt(0)
        : statuses.isEmpty
        ? _status('pending')
        : statuses.first;
    if (json['state'] == 'confirmed') detailJson = _detail(status: 'confirmed');
    return PaymentStatus.fromJson(json);
  }

  @override
  Future<RegistrationDetail> cancel(String reference) async {
    cancelled.add(reference);
    detailJson = {..._detail(), 'status': 'cancelled', 'cancel_rule': 'closed'};
    return RegistrationDetail.fromJson(detailJson);
  }
}

class FakeCheckout implements CheckoutBrowser {
  FakeCheckout([this.result = CheckoutResult.returned]);

  CheckoutResult result;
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

class FakeClock implements PaymentClock {
  final waits = <Duration>[];

  @override
  Future<void> wait(Duration duration) async => waits.add(duration);
}

class FakeCalendar implements CalendarAdder {
  final added = <CalendarEntry>[];

  @override
  Future<bool> add(CalendarEntry entry) async {
    added.add(entry);
    return true;
  }
}

// ---------------------------------------------------------------------------
// Harness
// ---------------------------------------------------------------------------

class _World {
  final repo = FakeRepo();
  final checkout = FakeCheckout();
  final clock = FakeClock();
  PaymentClock? clockOverride;
  final calendar = FakeCalendar();

  Widget app({
    String start = '/programs/registrations/$_ref/pay',
    double textScale = 1,
    TextDirection? direction,
  }) {
    final router = GoRouter(
      initialLocation: start,
      routes: [
        ...registrationPaymentTopRoutes(),
        GoRoute(
          path: '/programs/registrations/:ref/cards',
          builder: (_, state) =>
              Text('route:cards:${state.pathParameters['ref']}'),
        ),
        GoRoute(
          path: '/programs',
          builder: (_, _) => const Text('route:/programs'),
          routes: [myRegistrationsTabRoute()],
        ),
      ],
    );
    return ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(_FakeAuth.new),
        programsRepositoryProvider.overrideWithValue(repo),
        checkoutBrowserProvider.overrideWithValue(checkout),
        paymentClockProvider.overrideWithValue(clockOverride ?? clock),
        paymentPollPolicyProvider.overrideWithValue(
          const PaymentPollPolicy(
            delays: [Duration(seconds: 2), Duration(seconds: 4)],
            timeout: Duration(seconds: 20),
          ),
        ),
        calendarAdderProvider.overrideWithValue(calendar),
        registrationCardCacheProvider.overrideWithValue(_NoCache()),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('en'),
        builder: (context, child) {
          Widget page = MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: true,
            ),
            child: child!,
          );
          if (direction != null) {
            page = Directionality(textDirection: direction, child: page);
          }
          return page;
        },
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
}

class _NoCache implements RegistrationCardCache {
  @override
  Future<Map<String, dynamic>?> read(String reference) async => null;

  @override
  Future<void> write(String reference, Map<String, dynamic> json) async {}

  @override
  Future<void> clear() async {}
}

void _phone(WidgetTester tester, {double width = 390, double height = 1000}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> _tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _open(WidgetTester tester, _World w, {String? start}) async {
  await tester.pumpWidget(start == null ? w.app() : w.app(start: start));
  await tester.pumpAndSettle();
}

Future<void> _scrollThrough(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  final scrollables = find.byType(Scrollable);
  if (scrollables.evaluate().isEmpty) return;
  for (var i = 0; i < 6; i++) {
    await tester.drag(scrollables.first, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }
}

void main() {
  group('Models', () {
    test('status from the server', () {
      final s = PaymentStatus.fromJson(
        _status('failed', channel: 'card', noMoneyTaken: true),
      );
      expect(s.state, PaymentState.failed);
      expect(s.noMoneyTaken, isTrue);
      expect(s.channel, 'card');
      expect(s.expiresAt, isNotNull);
      expect(
        PaymentStatus.fromJson({'state': 'paid_not_confirmed'}).state,
        PaymentState.paidNotConfirmed,
      );
      expect(PaymentStatus.fromJson(const {}).state, PaymentState.pending);
    });

    test('the callback URL is recognised, its query ignored', () {
      const cb = 'https://api.example.org/api/mobile/v1/payments/return/';
      expect(isCheckoutReturn('$cb?trxref=T1&reference=T1', cb), isTrue);
      expect(
        isCheckoutReturn(
          'https://api.example.org/api/mobile/v1/payments/return',
          cb,
        ),
        isTrue,
      );
      expect(
        isCheckoutReturn('https://checkout.paystack.com/abc', cb),
        isFalse,
      );
      expect(
        isCheckoutReturn(
          'https://evil.example.org/api/mobile/v1/payments/return/',
          cb,
        ),
        isFalse,
      );
      expect(isCheckoutReturn(cb, ''), isFalse);
      expect(
        checkoutNavigation('tel:+233200000000', cb),
        CheckoutNavigation.external,
      );
      expect(
        checkoutNavigation('https://checkout.paystack.com/x', cb),
        CheckoutNavigation.allow,
      );
    });

    test('poll policy backs off and repeats the last wait', () {
      const p = PaymentPollPolicy(
        delays: [Duration(seconds: 2), Duration(seconds: 5)],
      );
      expect(p.delayAfter(0), const Duration(seconds: 2));
      expect(p.delayAfter(1), const Duration(seconds: 5));
      expect(p.delayAfter(9), const Duration(seconds: 5));
    });
  });

  group('Checkout web view (7.18)', () {
    Future<CheckoutResult?> openCheckout(
      WidgetTester tester, {
      required String navigateTo,
      bool close = false,
    }) async {
      CheckoutResult? result;
      final checkout = const PaymentCheckout(
        authorizationUrl: 'https://checkout.paystack.com/abc',
        reference: 'PSK-1',
        callbackUrl: 'https://api.example.org/return/',
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            checkoutViewBuilderProvider.overrideWithValue((
              context, {
              required url,
              required onNavigation,
              required onProgress,
            }) {
              return Center(
                child: TextButton(
                  key: const ValueKey('fake-page'),
                  onPressed: () {
                    onProgress(100);
                    onNavigation(navigateTo);
                  },
                  child: Text('page:${url.host}'),
                ),
              );
            }),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => TextButton(
                key: const ValueKey('open'),
                onPressed: () async {
                  result = await const WebViewCheckoutBrowser().open(
                    context,
                    checkout,
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('open')));
      // The loading bar runs until the page reports progress, so no settle.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('page:checkout.paystack.com'), findsOneWidget);
      expect(find.text('Secure checkout'), findsOneWidget);
      if (close) {
        await tester.tap(find.byKey(const ValueKey('checkout-close')));
      } else {
        await tester.tap(find.byKey(const ValueKey('fake-page')));
      }
      await tester.pumpAndSettle();
      return result;
    }

    testWidgets('closes itself when it reaches the callback URL', (
      tester,
    ) async {
      final result = await openCheckout(
        tester,
        navigateTo: 'https://api.example.org/return/?reference=PSK-1',
      );
      expect(result, CheckoutResult.returned);
      expect(find.byKey(const ValueKey('fake-page')), findsNothing);
    });

    testWidgets('another Paystack page stays open', (tester) async {
      final result = await openCheckout(
        tester,
        navigateTo: 'https://checkout.paystack.com/abc/otp',
      );
      expect(result, isNull);
      expect(find.byKey(const ValueKey('fake-page')), findsOneWidget);
    });

    testWidgets('Close is "closed", never paid', (tester) async {
      final result = await openCheckout(
        tester,
        navigateTo: 'https://checkout.paystack.com/abc',
        close: true,
      );
      expect(result, CheckoutResult.closed);
    });
  });

  group('Payment method (7.17)', () {
    testWidgets('amount, methods, lock note; mobile money by default', (
      tester,
    ) async {
      _phone(tester);
      final w = _World()..repo.statuses.add(_status('confirmed'));
      await _open(tester, w);
      expect(find.text('How would you like to pay?'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('pay-amount'))).data,
        'GHS 4,110.00',
      );
      expect(find.text('3 people'), findsOneWidget);
      expect(
        find.text('MTN MoMo, Telecel Cash, AirtelTigo Money'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Paid securely through Paystack'),
        findsOneWidget,
      );
      await _tapKey(tester, 'pay-continue');
      expect(w.repo.channels, [PaymentChannel.mobileMoney]);
      expect(w.checkout.opened, ['https://checkout.paystack.com/abc']);
    });

    testWidgets('choosing card sends the card channel', (tester) async {
      _phone(tester);
      final w = _World()
        ..repo.statuses.add(_status('confirmed', channel: 'card'));
      await _open(tester, w);
      await _tapKey(tester, 'pay-method-card');
      await _tapKey(tester, 'pay-continue');
      expect(w.repo.channels, [PaymentChannel.card]);
    });

    testWidgets('?channel=card preselects the card', (tester) async {
      _phone(tester);
      final w = _World()
        ..repo.statuses.add(_status('confirmed', channel: 'card'));
      await _open(
        tester,
        w,
        start: registrationPayRoute(_ref, channel: PaymentChannel.card),
      );
      await _tapKey(tester, 'pay-continue');
      expect(w.repo.channels, [PaymentChannel.card]);
    });

    testWidgets('a start that fails stays and says so', (tester) async {
      _phone(tester);
      final w = _World()
        ..repo.initError = DioException(requestOptions: RequestOptions());
      await _open(tester, w);
      await _tapKey(tester, 'pay-continue');
      expect(find.byKey(const ValueKey('pay-start-error')), findsOneWidget);
      expect(w.checkout.opened, isEmpty);
    });

    testWidgets('an expired hold says the time has run out', (tester) async {
      _phone(tester);
      final w = _World()..repo.initError = const RegistrationRefused('expired');
      await _open(tester, w);
      await _tapKey(tester, 'pay-continue');
      expect(find.byKey(const ValueKey('pay-expired')), findsOneWidget);
      expect(find.textContaining('not paid in time'), findsOneWidget);
    });
  });

  group('Processing (7.19) and outcomes', () {
    testWidgets('polls with back-off until confirmed, then success (7.20)', (
      tester,
    ) async {
      _phone(tester);
      final w = _World()
        ..repo.statuses.addAll([
          _status('pending'),
          _status('pending'),
          _status('confirmed'),
        ]);
      await _open(tester, w);
      await _tapKey(tester, 'pay-continue');
      expect(w.repo.statusCalls, 3);
      expect(w.clock.waits, const [Duration(seconds: 2), Duration(seconds: 4)]);
      expect(find.byKey(const ValueKey('pay-success')), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('pay-receipt-number')))
            .data,
        'R-2026-01873',
      );
      expect(find.text('Mobile money ••• 0824'), findsOneWidget);
      expect(find.text('T581•••204'), findsOneWidget);
    });

    testWidgets('the steps are a live region', (tester) async {
      _phone(tester);
      final handle = tester.ensureSemantics();
      // Holds the processing screen until released.
      final gate = _GateClock();
      final w = _World()..clockOverride = gate;
      await tester.pumpWidget(w.app());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pay-continue')));
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const ValueKey('pay-processing')), findsOneWidget);
      final semantics = tester.getSemantics(
        find.bySemanticsLabel(RegExp('Approved on your phone, done')),
      );
      expect(semantics.label, contains('Checking with Paystack, in progress'));
      expect(semantics.label, contains('Reserving your 2 rooms, waiting'));
      expect(find.textContaining('You can close the app'), findsOneWidget);
      w.repo.statuses.add(_status('confirmed'));
      gate.release();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('pay-success')), findsOneWidget);
      handle.dispose();
    });

    testWidgets('timeout leaves it pending: "we\'ll notify you"', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await _open(tester, w);
      await _tapKey(tester, 'pay-continue');
      expect(find.byKey(const ValueKey('pay-pending')), findsOneWidget);
      expect(find.textContaining('notify you'), findsOneWidget);
      // 2 + 4 + 4 + 4 + 4 + 4 = 22 ≥ 20 s.
      expect(w.repo.statusCalls, 7);
      w.repo.statuses
        ..clear()
        ..add(_status('confirmed'));
      await _tapKey(tester, 'pay-check-again');
      expect(find.byKey(const ValueKey('pay-success')), findsOneWidget);
    });

    testWidgets('failed card: reason, Paystack\'s words, no money taken, '
        'held until', (tester) async {
      _phone(tester);
      final w = _World()
        ..repo.statuses.add(
          _status(
            'failed',
            channel: 'card',
            noMoneyTaken: true,
            failureMessage: 'Declined',
          ),
        );
      await _open(tester, w);
      await _tapKey(tester, 'pay-method-card');
      await _tapKey(tester, 'pay-continue');
      expect(find.byKey(const ValueKey('pay-failed')), findsOneWidget);
      expect(find.textContaining('card payment was declined'), findsOneWidget);
      expect(find.text('Paystack says: Declined'), findsOneWidget);
      expect(find.text('No money was taken.'), findsOneWidget);
      expect(find.textContaining('normally returned'), findsNothing);
      expect(find.textContaining('Your places are held until'), findsOneWidget);
    });

    testWidgets('failed mobile money never claims no money was taken', (
      tester,
    ) async {
      _phone(tester);
      final w = _World()..repo.statuses.add(_status('failed'));
      await _open(tester, w);
      await _tapKey(tester, 'pay-continue');
      expect(find.textContaining('declined or timed out'), findsOneWidget);
      expect(find.text('No money was taken.'), findsNothing);
      expect(find.textContaining('normally returned'), findsOneWidget);
    });

    testWidgets('Try again repeats the method; another method goes back', (
      tester,
    ) async {
      _phone(tester);
      final w = _World()..repo.statuses.add(_status('failed'));
      await _open(tester, w);
      await _tapKey(tester, 'pay-continue');
      await _tapKey(tester, 'pay-try-again');
      expect(w.repo.channels, [
        PaymentChannel.mobileMoney,
        PaymentChannel.mobileMoney,
      ]);
      await _tapKey(tester, 'pay-switch-method');
      expect(find.text('How would you like to pay?'), findsOneWidget);
    });

    testWidgets('cancel the registration from a failure', (tester) async {
      _phone(tester);
      final w = _World()..repo.statuses.add(_status('failed'));
      await _open(tester, w);
      await _tapKey(tester, 'pay-continue');
      await _tapKey(tester, 'pay-cancel-registration');
      await _tapKey(tester, 'pay-cancel-confirm');
      expect(w.repo.cancelled, [_ref]);
      expect(find.text('Cancelled'), findsWidgets);
      // Let the snack bar go.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('closing the checkout early: not completed, then retry', (
      tester,
    ) async {
      _phone(tester);
      final w = _World()..checkout.result = CheckoutResult.closed;
      await _open(tester, w);
      await _tapKey(tester, 'pay-continue');
      expect(find.byKey(const ValueKey('pay-not-completed')), findsOneWidget);
      expect(find.byKey(const ValueKey('pay-success')), findsNothing);
      expect(find.text('No money was taken.'), findsNothing);
      // One question to the server, no polling.
      expect(w.repo.statusCalls, 1);
      expect(w.clock.waits, isEmpty);
      w.checkout.result = CheckoutResult.returned;
      w.repo.statuses.add(_status('confirmed'));
      await _tapKey(tester, 'pay-try-again');
      expect(w.checkout.opened, hasLength(2));
      expect(find.byKey(const ValueKey('pay-success')), findsOneWidget);
    });

    testWidgets('closed after paying anyway: the server says confirmed', (
      tester,
    ) async {
      _phone(tester);
      final w = _World()
        ..checkout.result = CheckoutResult.closed
        ..repo.statuses.add(_status('confirmed'));
      await _open(tester, w);
      await _tapKey(tester, 'pay-continue');
      expect(find.byKey(const ValueKey('pay-success')), findsOneWidget);
    });

    testWidgets('paid but the places had gone', (tester) async {
      _phone(tester);
      final w = _World()..repo.statuses.add(_status('paid_not_confirmed'));
      await _open(tester, w);
      await _tapKey(tester, 'pay-continue');
      expect(find.byKey(const ValueKey('pay-paid-issue')), findsOneWidget);
      expect(find.textContaining('contact you about a refund'), findsOneWidget);
    });

    testWidgets('success links: receipt', (tester) async {
      _phone(tester);
      final w = _World()..repo.statuses.add(_status('confirmed'));
      await _open(tester, w);
      await _tapKey(tester, 'pay-continue');
      await _tapKey(tester, 'pay-view-receipt');
      expect(find.text('R-2026-01873'), findsWidgets);
      expect(find.text('Receipt'), findsWidgets);
    });

    testWidgets('success links: my registration → confirmation (7.22)', (
      tester,
    ) async {
      _phone(tester);
      final w = _World()..repo.statuses.add(_status('confirmed'));
      await _open(tester, w);
      await _tapKey(tester, 'pay-continue');
      await _tapKey(tester, 'pay-see-registration');
      expect(find.byKey(const ValueKey('confirmation-title')), findsOneWidget);
    });

    testWidgets('an already confirmed registration skips to the '
        'confirmation', (tester) async {
      _phone(tester);
      final w = _World()..repo.detailJson = _detail(status: 'confirmed');
      await _open(tester, w);
      expect(find.byKey(const ValueKey('confirmation-title')), findsOneWidget);
      expect(w.repo.channels, isEmpty);
    });
  });

  group('Confirmation (7.22)', () {
    testWidgets('programme, dates, venue, people, before you go, actions', (
      tester,
    ) async {
      _phone(tester);
      final w = _World()..repo.detailJson = _detail(status: 'confirmed');
      await _open(tester, w, start: registrationConfirmedRoute(_ref));
      expect(
        find.text('You’re registered for Harmattan Silent Retreat'),
        findsOneWidget,
      );
      final facts = tester
          .widget<Text>(find.byKey(const ValueKey('confirmation-facts')))
          .data!;
      expect(facts, contains('Aburi Retreat House'));
      expect(facts, contains('3 people'));
      expect(find.text('Kofi Mensah'), findsOneWidget);
      expect(find.byKey(const ValueKey('before-you-go')), findsOneWidget);
      expect(find.text('Bring a shawl and a water bottle.'), findsOneWidget);

      await _tapKey(tester, 'confirmation-calendar');
      final entry = w.calendar.added.single;
      expect(entry.title, 'Harmattan Silent Retreat');
      expect(entry.location, contains('Aburi Retreat House'));
      expect(entry.end.difference(entry.start).inDays, 1);

      await _tapKey(tester, 'confirmation-open-cards');
      expect(find.text('route:cards:$_ref'), findsOneWidget);
    });

    testWidgets('no before-you-go text: no section', (tester) async {
      _phone(tester);
      final w = _World()
        ..repo.detailJson = _detail(status: 'confirmed', beforeYouGo: '');
      await _open(tester, w, start: registrationConfirmedRoute(_ref));
      expect(find.byKey(const ValueKey('before-you-go')), findsNothing);
      await _tapKey(tester, 'confirmation-details');
      expect(find.byKey(const ValueKey('open-cards')), findsOneWidget);
    });
  });

  group('Resume from the registration (7.28)', () {
    testWidgets('Finish paying opens the checkout while held', (tester) async {
      _phone(tester);
      final w = _World()..repo.statuses.add(_status('confirmed'));
      await _open(tester, w, start: registrationRoute(_ref));
      expect(find.textContaining('Your places are held until'), findsOneWidget);
      await _tapKey(tester, 'finish-paying');
      expect(find.text('How would you like to pay?'), findsOneWidget);
      await _tapKey(tester, 'pay-continue');
      expect(find.byKey(const ValueKey('pay-success')), findsOneWidget);
    });
  });

  group('Small phone, large text (320×568, 1.6)', () {
    Future<void> check(
      WidgetTester tester,
      _World w, {
      String? start,
      String? tap,
      TextDirection? direction,
    }) async {
      _phone(tester, width: 320, height: 568);
      await tester.pumpWidget(
        w.app(
          start: start ?? '/programs/registrations/$_ref/pay',
          textScale: 1.6,
          direction: direction,
        ),
      );
      await tester.pumpAndSettle();
      if (tap != null) await _tapKey(tester, tap);
      await _scrollThrough(tester);
    }

    testWidgets('method', (tester) => check(tester, _World()));
    testWidgets(
      'method, right to left',
      (tester) => check(tester, _World(), direction: TextDirection.rtl),
    );
    testWidgets(
      'success',
      (tester) => check(
        tester,
        _World()..repo.statuses.add(_status('confirmed')),
        tap: 'pay-continue',
      ),
    );
    testWidgets(
      'failed',
      (tester) => check(
        tester,
        _World()
          ..repo.statuses.add(
            _status('failed', failureMessage: 'Transaction timed out'),
          ),
        tap: 'pay-continue',
      ),
    );
    testWidgets(
      'pending',
      (tester) => check(tester, _World(), tap: 'pay-continue'),
    );
    testWidgets(
      'confirmation',
      (tester) => check(
        tester,
        _World()..repo.detailJson = _detail(status: 'confirmed'),
        start: registrationConfirmedRoute(_ref),
      ),
    );
  });
}

/// A clock that holds the processing screen until released.
class _GateClock implements PaymentClock {
  final _gate = Completer<void>();

  void release() => _gate.complete();

  @override
  Future<void> wait(Duration duration) => _gate.future;
}
