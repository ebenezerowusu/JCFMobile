import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/programs/program_detail_screen.dart';
import 'package:jcf_mobile/features/programs/programs_repository.dart';
import 'package:jcf_mobile/features/programs/registration_models.dart';
import 'package:jcf_mobile/features/programs/registration_routes.dart';
import 'package:jcf_mobile/features/programs/registration_services.dart';
import 'package:jcf_mobile/features/programs/registration_widgets.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

// ---------------------------------------------------------------------------
// Data
// ---------------------------------------------------------------------------

String _day(int fromToday) {
  final now = DateTime.now();
  final d = DateTime(now.year, now.month, now.day + fromToday);
  return '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

Map<String, dynamic> _program({
  String title = 'Harmattan Silent Retreat',
  int startsIn = 3,
  String? freeUntil,
  bool coordinates = true,
}) => {
  'id': 1,
  'slug': 'harmattan-2026',
  'title': title,
  'starts_on': _day(startsIn),
  'ends_on': _day(startsIn + 1),
  'venue_name': 'Aburi Retreat House',
  'venue_address': 'Aburi, Eastern Region',
  'location': 'Aburi',
  'latitude': coordinates ? '5.848000' : null,
  'longitude': coordinates ? '-0.175000' : null,
  'image_url': '',
  'free_cancellation_until': freeUntil,
};

Map<String, dynamic> _summary({
  String reference = 'JCF-2026-00142',
  String status = 'confirmed',
  Map<String, dynamic>? program,
  int quantity = 3,
  String amount = '4110.00',
  String receipt = 'R-2026-01873',
  String? expiresAt,
  bool attended = false,
}) => {
  'id': 142,
  'reference': reference,
  'status': status,
  'program': program ?? _program(),
  'quantity': quantity,
  'amount': amount,
  'currency': 'GHS',
  'tier_name': 'Twin room',
  'expires_at': expiresAt,
  'created_at': '2026-12-01T10:00:00Z',
  'confirmed_at': null,
  'receipt_number': receipt,
  'attended': attended,
};

Map<String, dynamic> _detail({
  String status = 'confirmed',
  String cancelRule = 'contact_centre',
  String? freeUntil,
  bool paid = true,
}) => {
  ..._summary(
    status: status,
    program: _program(freeUntil: freeUntil),
    receipt: paid ? 'R-2026-01873' : '',
  ),
  'participants': [
    {
      'position': 1,
      'full_name': 'Ama Mensah',
      'age_group': 'adult',
      'code': 'JCF-2026-00142-1',
      'addons': ['Shuttle'],
      'checked_in_at': null,
    },
    {
      'position': 2,
      'full_name': 'Kofi Mensah',
      'age_group': 'adult',
      'code': 'JCF-2026-00142-2',
      'addons': ['Shuttle'],
      'checked_in_at': null,
    },
    {
      'position': 3,
      'full_name': 'Esi Mensah',
      'age_group': 'child',
      'code': 'JCF-2026-00142-3',
      'addons': <String>[],
      'checked_in_at': null,
    },
  ],
  'rooms': {'tier_name': 'Twin room', 'beds_per_room': 2, 'count': 2},
  'price_lines': [
    {
      'label': 'Programme fee',
      'unit_amount': '500.00',
      'quantity': 3,
      'amount': '1500.00',
    },
    {
      'label': 'Twin room',
      'unit_amount': '750.00',
      'quantity': 3,
      'amount': '2250.00',
    },
    {
      'label': 'Shuttle',
      'unit_amount': '120.00',
      'quantity': 3,
      'amount': '360.00',
    },
  ],
  'payment': paid
      ? {
          'paid_at': '2026-12-03T10:42:00Z',
          'amount_paid': '4110.00',
          'channel': 'mobile_money',
          'brand': 'MTN',
          'last4': '0824',
          'method': 'Mobile money ••• 0824',
        }
      : null,
  'receipt': paid
      ? {
          'number': 'R-2026-01873',
          'pdf_path': 'registrations/JCF-2026-00142/receipt.pdf',
        }
      : null,
  'cancel_rule': cancelRule,
  'qr_url': '',
};

// ---------------------------------------------------------------------------
// Fakes
// ---------------------------------------------------------------------------

class _FakeAuth extends AuthController {
  _FakeAuth(this.member);

  final Member? member;

  @override
  Future<Member?> build() async => member;
}

const _member = Member(
  id: '3',
  fullName: 'Ama Mensah',
  email: 'ama@example.com',
  phone: '+233200000003',
  isMember: true,
  isStudent: false,
);

class FakeProgramsRepo extends ProgramsRepository {
  FakeProgramsRepo() : super(Dio());

  Map<String, dynamic> upcoming = {
    'counts': {'upcoming': 2, 'past': 2},
    'results': [
      _summary(
        reference: 'JCF-2026-00150',
        status: 'pending',
        program: _program(title: 'Weekend Retreat for Students', startsIn: 70),
        quantity: 1,
        amount: '600.00',
        receipt: '',
        expiresAt: DateTime.now()
            .toUtc()
            .add(const Duration(hours: 20))
            .toIso8601String(),
      ),
      _summary(),
    ],
  };
  Map<String, dynamic> past = {
    'counts': {'upcoming': 2, 'past': 2},
    'results': [
      _summary(
        reference: 'JCF-2026-00031',
        program: _program(title: 'Conscious Parenting Workshop', startsIn: -70),
        attended: true,
      ),
      _summary(
        reference: 'JCF-2026-00040',
        status: 'cancelled',
        program: _program(title: 'Online Silent Morning', startsIn: -100),
      ),
    ],
  };
  Map<String, dynamic> detailJson = _detail();
  bool offline = false;
  final cancelCalls = <String>[];
  final pdfCalls = <String>[];

  @override
  Future<Program> detail(String slug) async => Program.fromJson({
    'id': 1,
    'slug': slug,
    'title': 'Harmattan Silent Retreat',
    'year': 2026,
    'requires_payment': true,
    'my_registration_reference': 'JCF-2026-00142',
  });

  @override
  Future<MyRegistrationsPage> mine(String when) async =>
      MyRegistrationsPage.fromJson(when == 'past' ? past : upcoming);

  @override
  Future<RegistrationDetail> registration(String reference) async {
    if (offline) throw DioException(requestOptions: RequestOptions());
    return RegistrationDetail.fromJson(detailJson);
  }

  @override
  Future<RegistrationDetail> cancel(String reference) async {
    cancelCalls.add(reference);
    detailJson = {
      ...detailJson,
      'status': 'cancelled',
      'cancel_rule': 'closed',
    };
    return RegistrationDetail.fromJson(detailJson);
  }

  @override
  Future<Uint8List> receiptPdf(String reference) async {
    pdfCalls.add(reference);
    return Uint8List.fromList('%PDF-1.4'.codeUnits);
  }
}

class FakeCardCache implements RegistrationCardCache {
  final store = <String, Map<String, dynamic>>{};
  int writes = 0;

  @override
  Future<Map<String, dynamic>?> read(String reference) async =>
      store[reference];

  @override
  Future<void> write(String reference, Map<String, dynamic> json) async {
    writes++;
    store[reference] = json;
  }

  @override
  Future<void> clear() async => store.clear();
}

class FakeBrightness implements CardBrightness {
  final calls = <String>[];

  @override
  Future<void> raise() async => calls.add('raise');

  @override
  Future<void> restore() async => calls.add('restore');
}

class FakeDirections implements DirectionsLauncher {
  final calls = <(double?, double?, String)>[];

  @override
  Future<bool> open({
    double? latitude,
    double? longitude,
    String query = '',
  }) async {
    calls.add((latitude, longitude, query));
    return true;
  }
}

class FakeReceiptSharing implements ReceiptSharing {
  final pdfs = <String>[];
  final texts = <String>[];

  @override
  Future<bool> sharePdf(Uint8List bytes, String fileName) async {
    pdfs.add(fileName);
    return true;
  }

  @override
  Future<bool> shareText(String text) async {
    texts.add(text);
    return true;
  }
}

// ---------------------------------------------------------------------------
// Harness
// ---------------------------------------------------------------------------

class _World {
  final repo = FakeProgramsRepo();
  final cache = FakeCardCache();
  final brightness = FakeBrightness();
  final directions = FakeDirections();
  final sharing = FakeReceiptSharing();

  Widget app({
    String start = myRegistrationsRoute,
    Member? member = _member,
    double textScale = 1,
    TextDirection? direction,
    Widget? home,
  }) {
    final router = GoRouter(
      initialLocation: start,
      routes: [
        registrationCardsTopRoute(),
        GoRoute(
          path: '/programs',
          builder: (_, _) => home ?? const Text('route:/programs'),
          routes: [myRegistrationsTabRoute()],
        ),
        GoRoute(path: '/more', builder: (_, _) => const Text('route:/more')),
        GoRoute(path: '/login', builder: (_, _) => const Text('route:/login')),
      ],
    );
    return ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(() => _FakeAuth(member)),
        programsRepositoryProvider.overrideWithValue(repo),
        registrationCardCacheProvider.overrideWithValue(cache),
        cardBrightnessProvider.overrideWithValue(brightness),
        directionsLauncherProvider.overrideWithValue(directions),
        receiptSharingProvider.overrideWithValue(sharing),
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

void _phone(WidgetTester tester, {double width = 390, double height = 1800}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> _scrollThrough(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  final scrollables = find.byType(Scrollable);
  if (scrollables.evaluate().isEmpty) return;
  for (var i = 0; i < 8; i++) {
    await tester.drag(scrollables.first, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('Models', () {
    test('decimals sent as strings are read', () {
      final d = RegistrationDetail.fromJson(_detail());
      expect(d.amount, 4110);
      expect(d.priceLines.first.amount, 1500);
      expect(d.program.latitude, closeTo(5.848, 0.0001));
      expect(d.payment!.last4, '0824');
      expect(d.cancelRule, CancelRule.contactCentre);
      expect(d.participants[2].initials, 'EM');
      expect(d.roomCount, 2);
    });

    test('the programme list reads decimal strings too', () {
      final r = Registration.fromJson({
        'id': 1,
        'reference': 'JCF-2026-00001',
        'amount': '600.00',
        'status': 'pending',
      });
      expect(r.amount, 600);
      final p = Program.fromJson({
        'id': 1,
        'slug': 's',
        'title': 'T',
        'is_full': true,
        'max_people_per_registration': 4,
        'my_registration_reference': 'JCF-2026-00001',
        'accommodation_tiers': [
          {
            'id': 1,
            'name': 'Twin',
            'price_per_person': '750.00',
            'beds_per_room': 2,
          },
        ],
      });
      expect(p.isFull, isTrue);
      expect(p.maxPeoplePerRegistration, 4);
      expect(p.tiers.single.pricePerPerson, 750);
      expect(p.tiers.single.bedsPerRoom, 2);
      expect(p.myRegistrationReference, 'JCF-2026-00001');
    });

    test('directions use the coordinates, else the address', () {
      final android = DeviceDirectionsLauncher.link(
        latitude: 5.848,
        longitude: -0.175,
        platform: TargetPlatform.android,
      );
      expect(android.host, 'www.google.com');
      expect(android.queryParameters['destination'], '5.848,-0.175');
      final ios = DeviceDirectionsLauncher.link(
        query: 'Aburi Retreat House',
        platform: TargetPlatform.iOS,
      );
      expect(ios.host, 'maps.apple.com');
      expect(ios.queryParameters['daddr'], 'Aburi Retreat House');
    });
  });

  group('My registrations (7.25–7.27)', () {
    testWidgets('upcoming: unpaid first, next up, then the list', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app());
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('pending-JCF-2026-00150')),
        findsOneWidget,
      );
      expect(find.text('Payment not finished'), findsWidgets);
      expect(find.textContaining('held until'), findsOneWidget);
      expect(find.text('Next up · in 3 days'), findsOneWidget);
      expect(find.text('Upcoming · 2'), findsOneWidget);
      expect(find.text('Past · 2'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('upcoming-JCF-2026-00142')),
        findsOneWidget,
      );
      expect(find.text('Aburi · 3 people · Twin room'), findsOneWidget);
      expect(find.text('Confirmed · paid'), findsOneWidget);
    });

    testWidgets('past: attended and cancelled', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Past · 2'));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('past-JCF-2026-00031')), findsOneWidget);
      expect(find.text('Attended'), findsOneWidget);
      expect(find.text('Cancelled'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('upcoming-JCF-2026-00142')),
        findsNothing,
      );
    });

    testWidgets('?tab=past opens on Past', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '$myRegistrationsRoute?tab=past'));
      await tester.pumpAndSettle();
      expect(find.text('Conscious Parenting Workshop'), findsOneWidget);
    });

    testWidgets('empty upcoming offers the programmes', (tester) async {
      _phone(tester);
      final w = _World()
        ..repo.upcoming = {
          'counts': {'upcoming': 0, 'past': 0},
          'results': <Object>[],
        };
      await tester.pumpWidget(w.app());
      await tester.pumpAndSettle();
      expect(find.text('Nothing coming up'), findsOneWidget);
      await tester.tap(find.text('Browse programmes'));
      await tester.pumpAndSettle();
      expect(find.text('route:/programs'), findsOneWidget);
    });

    testWidgets('a guest is asked to sign in', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(member: null));
      await tester.pumpAndSettle();
      expect(find.text('Sign in to see your registrations'), findsOneWidget);
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('route:/login'), findsOneWidget);
    });

    testWidgets('the QR quick action opens the cards', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('quick-JCF-2026-00142')));
      await tester.pumpAndSettle();
      expect(find.text('1 of 3'), findsOneWidget);
    });
  });

  group('Registration detail (7.28)', () {
    testWidgets('shows status, venue, people, rooms, amounts and receipt', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: registrationRoute('JCF-2026-00142')),
      );
      await tester.pumpAndSettle();

      expect(find.text('JCF-2026-00142'), findsOneWidget);
      expect(find.text('Harmattan Silent Retreat'), findsOneWidget);
      expect(find.text('Confirmed · paid'), findsOneWidget);
      expect(find.text('In 3 days'), findsOneWidget);
      expect(find.text('Aburi Retreat House'), findsOneWidget);
      expect(find.text('Aburi, Eastern Region'), findsOneWidget);
      expect(find.text('3 people'), findsOneWidget);
      expect(find.text('Kofi Mensah'), findsOneWidget);
      expect(find.text('Twin room · Shuttle'), findsNWidgets(2));
      expect(find.text('2 × Twin room'), findsOneWidget);
      expect(find.text('Programme fee × 3'), findsOneWidget);
      expect(find.text('GHS 4,110.00'), findsOneWidget);
      expect(find.text('Mobile money ••• 0824'), findsOneWidget);
      expect(find.text('R-2026-01873'), findsOneWidget);
    });

    testWidgets('Directions opens maps at the venue', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: registrationRoute('JCF-2026-00142')),
      );
      await tester.pumpAndSettle();
      await _tapVisible(tester, find.byKey(const ValueKey('directions')));
      expect(w.directions.calls.single.$1, closeTo(5.848, 0.0001));
      expect(w.directions.calls.single.$2, closeTo(-0.175, 0.0001));
      expect(w.directions.calls.single.$3, contains('Aburi Retreat House'));
    });

    testWidgets('cancel is offered before the free-cancellation date', (
      tester,
    ) async {
      _phone(tester);
      final until = DateTime.now()
          .add(const Duration(days: 2))
          .toUtc()
          .toIso8601String();
      final w = _World()
        ..repo.detailJson = _detail(cancelRule: 'allowed', freeUntil: until);
      await tester.pumpWidget(
        w.app(start: registrationRoute('JCF-2026-00142')),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Free cancellation until'), findsOneWidget);
      await _tapVisible(tester, find.byKey(const ValueKey('cancel-place')));
      expect(
        find.text(
          'Your places will be released. Refunds are made by your centre, '
          'not in the app.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('cancel-confirm')));
      await tester.pumpAndSettle();
      expect(w.repo.cancelCalls, ['JCF-2026-00142']);
      expect(find.text('Cancelled'), findsOneWidget);
      expect(find.byKey(const ValueKey('cancel-place')), findsNothing);
    });

    testWidgets('after the date: contact your centre, no cancel button', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: registrationRoute('JCF-2026-00142')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('cancel-place')), findsNothing);
      expect(find.byKey(const ValueKey('contact-centre')), findsOneWidget);
      expect(
        find.text(
          'Free cancellation has ended. To change or cancel, contact your '
          'centre.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a confirmed registration is saved for offline cards', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: registrationRoute('JCF-2026-00142')),
      );
      await tester.pumpAndSettle();
      expect(w.cache.store.keys, ['JCF-2026-00142']);
    });

    testWidgets('a person\'s QR opens their card', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: registrationRoute('JCF-2026-00142')),
      );
      await tester.pumpAndSettle();
      await _tapVisible(tester, find.byKey(const ValueKey('qr-2')));
      expect(find.text('2 of 3'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('card-JCF-2026-00142-2')),
        findsOneWidget,
      );
    });

    testWidgets('the receipt link opens the receipt', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: registrationRoute('JCF-2026-00142')),
      );
      await tester.pumpAndSettle();
      await _tapVisible(tester, find.byKey(const ValueKey('receipt-link')));
      expect(find.text('Total paid'), findsOneWidget);
    });

    testWidgets('unpaid: held until and Finish paying, no cards', (
      tester,
    ) async {
      _phone(tester);
      final w = _World()
        ..repo.detailJson = {
          ..._detail(status: 'pending', cancelRule: 'allowed', paid: false),
          'expires_at': DateTime.now()
              .toUtc()
              .add(const Duration(hours: 5))
              .toIso8601String(),
        };
      await tester.pumpWidget(
        w.app(start: registrationRoute('JCF-2026-00142')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('finish-paying')), findsOneWidget);
      expect(find.textContaining('Your places are held until'), findsOneWidget);
      expect(find.byKey(const ValueKey('open-cards')), findsNothing);
      expect(find.byKey(const ValueKey('receipt-link')), findsNothing);
      expect(w.cache.store, isEmpty);
    });
  });

  group('QR cards (7.23)', () {
    testWidgets('one card per person, swipeable, brightness raised', (
      tester,
    ) async {
      _phone(tester, height: 900);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: registrationCardsRoute('JCF-2026-00142')),
      );
      await tester.pumpAndSettle();
      expect(w.brightness.calls, ['raise']);
      expect(find.text('1 of 3'), findsOneWidget);
      expect(find.text('Ama Mensah'), findsOneWidget);
      expect(find.byType(QrImageView), findsOneWidget);
      final qr = tester.widget<QrImageView>(find.byType(QrImageView));
      expect(qr.key, const ValueKey('qr-JCF-2026-00142-1'));
      expect(
        find.bySemanticsLabel('Check-in QR code for Ama Mensah'),
        findsOneWidget,
      );
      expect(find.text('Shuttle'), findsOneWidget);

      await tester.drag(
        find.byKey(const ValueKey('cards')),
        const Offset(-400, 0),
      );
      await tester.pumpAndSettle();
      expect(find.text('2 of 3'), findsOneWidget);
      expect(find.text('Kofi Mensah'), findsOneWidget);
      expect(w.cache.writes, 1);

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(w.brightness.calls, ['raise', 'restore']);
    });

    testWidgets('offline: shown from the saved cards', (tester) async {
      _phone(tester, height: 900);
      final w = _World()..repo.offline = true;
      w.cache.store['JCF-2026-00142'] = _detail();
      await tester.pumpWidget(
        w.app(start: registrationCardsRoute('JCF-2026-00142', person: 3)),
      );
      await tester.pumpAndSettle();
      expect(find.text('3 of 3'), findsOneWidget);
      expect(find.text('Esi Mensah'), findsOneWidget);
      expect(find.text('Offline · showing your saved cards'), findsOneWidget);
      expect(w.brightness.calls, ['raise']);
    });

    testWidgets('offline with nothing saved says so', (tester) async {
      _phone(tester, height: 900);
      final w = _World()..repo.offline = true;
      await tester.pumpWidget(
        w.app(start: registrationCardsRoute('JCF-2026-00142')),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('You’re offline'), findsOneWidget);
      expect(find.byType(QrImageView), findsNothing);
    });

    testWidgets('an unpaid registration has no cards yet', (tester) async {
      _phone(tester, height: 900);
      final w = _World()
        ..repo.detailJson = _detail(status: 'pending', paid: false);
      await tester.pumpWidget(
        w.app(start: registrationCardsRoute('JCF-2026-00142')),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('QR cards appear once the registration is confirmed.'),
        findsOneWidget,
      );
      expect(w.cache.writes, 0);
    });
  });

  group('Receipt (7.24)', () {
    testWidgets('number, method, lines and total', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: registrationReceiptRoute('JCF-2026-00142')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('receipt-number')), findsOneWidget);
      expect(find.text('R-2026-01873'), findsOneWidget);
      expect(find.text('Mobile money ••• 0824'), findsOneWidget);
      expect(find.text('Shuttle × 3'), findsOneWidget);
      expect(find.text('GHS 360.00'), findsOneWidget);
      expect(find.text('GHS 4,110.00'), findsOneWidget);
    });

    testWidgets('Download PDF hands the server PDF to the share sheet', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: registrationReceiptRoute('JCF-2026-00142')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('receipt-pdf')));
      await tester.pumpAndSettle();
      expect(w.repo.pdfCalls, ['JCF-2026-00142']);
      expect(w.sharing.pdfs, ['Receipt-R-2026-01873']);
    });

    testWidgets('Share sends the receipt as text', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: registrationReceiptRoute('JCF-2026-00142')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('receipt-share')));
      await tester.pumpAndSettle();
      expect(w.sharing.texts.single, contains('R-2026-01873'));
      expect(w.sharing.texts.single, contains('Harmattan Silent Retreat'));
      expect(w.sharing.texts.single, contains('JCF-2026-00142'));
    });
  });

  group('Programme page', () {
    testWidgets('links to the member\'s registration', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(
        w.app(
          start: '/programs',
          home: const ProgramDetailScreen(slug: 'harmattan-2026'),
        ),
      );
      await tester.pumpAndSettle();
      await _tapVisible(
        tester,
        find.byKey(const ValueKey('program-my-registration')),
      );
      expect(find.text('Confirmed · paid'), findsOneWidget);
    });
  });

  group('Small phone, large text (320×568, 1.6)', () {
    for (final (name, route) in [
      ('my registrations', myRegistrationsRoute),
      ('past registrations', '$myRegistrationsRoute?tab=past'),
      ('registration detail', registrationRoute('JCF-2026-00142')),
      ('QR cards', registrationCardsRoute('JCF-2026-00142')),
      ('receipt', registrationReceiptRoute('JCF-2026-00142')),
    ]) {
      testWidgets('$name does not overflow', (tester) async {
        _phone(tester, width: 320, height: 568);
        final w = _World();
        await tester.pumpWidget(w.app(start: route, textScale: 1.6));
        await tester.pumpAndSettle();
        await _scrollThrough(tester);
      });
    }

    testWidgets('cancellable detail does not overflow', (tester) async {
      _phone(tester, width: 320, height: 568);
      final w = _World()
        ..repo.detailJson = _detail(
          cancelRule: 'allowed',
          freeUntil: DateTime.now()
              .add(const Duration(days: 3))
              .toUtc()
              .toIso8601String(),
        );
      await tester.pumpWidget(
        w.app(start: registrationRoute('JCF-2026-00142'), textScale: 1.6),
      );
      await tester.pumpAndSettle();
      await _scrollThrough(tester);
    });

    testWidgets('detail lays out right-to-left', (tester) async {
      _phone(tester, width: 320, height: 568);
      final w = _World();
      await tester.pumpWidget(
        w.app(
          start: registrationRoute('JCF-2026-00142'),
          textScale: 1.6,
          direction: TextDirection.rtl,
        ),
      );
      await tester.pumpAndSettle();
      await _scrollThrough(tester);
    });
  });
}
