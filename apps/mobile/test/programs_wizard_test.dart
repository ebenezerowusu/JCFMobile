import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/programs/program_detail_screen.dart';
import 'package:jcf_mobile/features/programs/program_routes.dart';
import 'package:jcf_mobile/features/programs/program_schedule_screen.dart';
import 'package:jcf_mobile/features/programs/programs_repository.dart';
import 'package:jcf_mobile/features/programs/registration_models.dart';
import 'package:jcf_mobile/features/payments/payment_models.dart';
import 'package:jcf_mobile/features/programs/registration_wizard_controller.dart';
import 'package:jcf_mobile/features/programs/registration_wizard_models.dart';
import 'package:jcf_mobile/features/programs/registration_wizard_screen.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

// ---------------------------------------------------------------------------
// Data
// ---------------------------------------------------------------------------

const _slug = 'harmattan-2026';

String _day(int fromToday) {
  final now = DateTime.now();
  final d = DateTime(now.year, now.month, now.day + fromToday);
  return '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

Map<String, dynamic> _programJson({
  bool requiresPayment = true,
  bool withTiers = true,
  int max = 3,
}) => {
  'id': 1,
  'slug': _slug,
  'title': 'Harmattan Silent Retreat',
  'year': 2026,
  'audience': 'members',
  'starts_on': _day(30),
  'ends_on': _day(31),
  'venue': 'Aburi Retreat House',
  'location': 'Aburi',
  'image_url': '',
  'requires_payment': requiresPayment,
  'currency': 'GHS',
  'type': 'retreat',
  'state': 'open',
  'places_left': 12,
  'capacity': 40,
  'from_price': '1250.00',
  'eligible': true,
  'max_people_per_registration': max,
  'whats_included': ['All meals', 'Teaching materials'],
  'guidelines_text': 'Keep noble silence from arrival to departure.',
  'cancellation_policy_text': '',
  'session_count': 4,
  'form_schema': [
    {
      'name': 'emergency_name',
      'label': 'Emergency contact name',
      'type': 'text',
      'required': true,
    },
    {
      'name': 'emergency_phone',
      'label': 'Emergency contact phone',
      'type': 'phone',
      'required': true,
    },
    {
      'name': 'been_before',
      'label': 'Attended a silent retreat before?',
      'type': 'yes_no',
      'required': true,
    },
    {
      'name': 'diet',
      'label': 'Dietary needs',
      'type': 'choice',
      'options': ['None', 'Vegetarian'],
      'per_person': true,
    },
  ],
  'prefill': {
    'full_name': 'Ama Mensah',
    'phone': '+233200000824',
    'email': 'ama@example.com',
    'answers': {'emergency_name': 'Kofi Mensah', 'been_before': 'true'},
  },
  'cost_line_items': [
    {
      'id': 1,
      'label': 'Programme fee',
      'amount': '500.00',
      'unit': 'per_person',
    },
    {
      'id': 2,
      'label': 'Shuttle from Accra',
      'amount': '120.00',
      'unit': 'per_person',
      'is_optional': true,
      'description': 'Sat 6:00 AM, return Sun 5:00 PM',
    },
  ],
  'accommodation_tiers': withTiers
      ? [
          {
            'id': 10,
            'name': 'Twin room',
            'description': 'Private bathroom',
            'price_per_person': '750.00',
            'beds_per_room': 2,
            'rooms_available': 3,
            'total_rooms': 3,
            'is_sold_out': false,
          },
          {
            'id': 11,
            'name': 'Private room',
            'description': 'Garden view',
            'price_per_person': '1100.00',
            'beds_per_room': 1,
            'rooms_available': 0,
            'total_rooms': 6,
            'is_sold_out': true,
          },
        ]
      : <Map<String, dynamic>>[],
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
    phone: '+233200000824',
    isMember: true,
    isStudent: false,
  );
}

class FakeRepo extends ProgramsRepository {
  FakeRepo() : super(Dio());

  Map<String, dynamic> programJson = _programJson();
  final quotes = <QuoteRequest>[];
  final payloads = <Map<String, dynamic>>[];
  final waitlist = <(String, bool)>[];
  final initialized = <String>[];
  Object? registerError;

  @override
  Future<Program> detail(String slug) async => Program.fromJson(programJson);

  @override
  Future<List<ScheduleDay>> schedule(String slug) async => scheduleFromJson({
    'days': [
      {
        'date': _day(30),
        'sessions': [
          {
            'start_time': '07:00',
            'title': 'Arrival and check-in',
            'location': 'Main hall',
          },
          {
            'start_time': '08:30',
            'end_time': '09:30',
            'title': 'Opening sitting',
            'leader': 'Dr. Baffour Jan',
          },
        ],
      },
      {
        'date': _day(31),
        'sessions': [
          {'start_time': '06:00', 'title': 'Morning chants'},
          {'start_time': '19:00', 'title': 'Closing circle'},
        ],
      },
    ],
  });

  /// The server's computation, for the fake: fee per person, the shuttle
  /// for each who chose it, the tier per person.
  @override
  Future<Quote> quote(QuoteRequest request) async {
    quotes.add(request);
    final people = request.people.length;
    final shuttle = request.people.where((p) => p.$2.contains('2')).length;
    final tier = switch (request.tierId) {
      '10' => 750,
      '11' => 1100,
      _ => 0,
    };
    final rooms = request.tierId == '10' ? (people + 1) ~/ 2 : people;
    return Quote.fromJson({
      'currency': 'GHS',
      'people': people,
      'rooms': request.tierId == null ? 0 : rooms,
      'total': '${500 * people + 120 * shuttle + tier * people}',
      'lines': [
        {
          'kind': 'fee',
          'id': 1,
          'label': 'Programme fee',
          'unit_amount': '500',
          'quantity': people,
          'amount': '${500 * people}',
        },
        if (shuttle > 0)
          {
            'kind': 'option',
            'id': 2,
            'label': 'Shuttle from Accra',
            'unit_amount': '120',
            'quantity': shuttle,
            'amount': '${120 * shuttle}',
          },
        if (request.tierId != null)
          {
            'kind': 'room',
            'id': request.tierId,
            'label': request.tierId == '10' ? 'Twin room' : 'Private room',
            'unit_amount': '$tier',
            'quantity': people,
            'rooms': rooms,
            'amount': '${tier * people}',
          },
      ],
    });
  }

  @override
  Future<void> setWaitlist(
    String slug,
    String tierId, {
    required bool join,
    int people = 1,
  }) async {
    waitlist.add((tierId, join));
  }

  @override
  Future<({bool requiresPayment, Registration registration})> register(
    String slug,
    Map<String, dynamic> payload,
  ) async {
    payloads.add(payload);
    if (registerError != null) throw registerError!;
    final paid = programJson['requires_payment'] == true;
    return (
      requiresPayment: paid,
      registration: Registration.fromJson({
        'id': 142,
        'reference': 'JCF-2026-00142',
        'status': paid ? 'pending' : 'confirmed',
        'amount': '2500.00',
      }),
    );
  }

  @override
  Future<PaymentCheckout> initializePayment(
    String reference, {
    PaymentChannel? channel,
  }) async {
    initialized.add(reference);
    return const PaymentCheckout(
      authorizationUrl: 'https://checkout.paystack.com/abc',
      reference: 'PSK-1',
    );
  }
}

// ---------------------------------------------------------------------------
// Harness
// ---------------------------------------------------------------------------

class _World {
  final repo = FakeRepo();

  Widget app({
    String start = '/programs/$_slug/register',
    double textScale = 1,
    TextDirection? direction,
  }) {
    final router = GoRouter(
      initialLocation: start,
      routes: [
        registrationWizardTopRoute(),
        GoRoute(
          path: '/programs',
          builder: (_, _) => const Text('route:/programs'),
          routes: [
            GoRoute(
              path: 'registrations/:ref/pay',
              builder: (_, state) =>
                  Text('route:pay:${state.pathParameters['ref']}'),
            ),
            GoRoute(
              path: 'registrations/:ref/confirmed',
              builder: (_, state) =>
                  Text('route:confirmed:${state.pathParameters['ref']}'),
            ),
            GoRoute(
              path: 'registrations/:ref',
              builder: (_, state) =>
                  Text('route:registration:${state.pathParameters['ref']}'),
            ),
            GoRoute(
              path: ':slug',
              builder: (_, state) =>
                  ProgramDetailScreen(slug: state.pathParameters['slug']!),
              routes: [programScheduleChildRoute()],
            ),
          ],
        ),
        GoRoute(path: '/login', builder: (_, _) => const Text('route:/login')),
      ],
    );
    return ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(_FakeAuth.new),
        programsRepositoryProvider.overrideWithValue(repo),
        quoteDebounceProvider.overrideWithValue(Duration.zero),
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

/// Amounts are formatted with a non-breaking space ("GHS\u00a0500.00").
Finder _money(String text) => find.byWidgetPredicate(
  (w) => w is Text && w.data?.replaceAll('\u00a0', ' ') == text,
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder, warnIfMissed: false);
  await tester.pumpAndSettle();
}

Future<void> _tapKey(WidgetTester tester, String key) =>
    _tap(tester, find.byKey(ValueKey(key)));

Future<void> _next(WidgetTester tester) => _tapKey(tester, 'wizard-next');

Finder _field(String key) => find.descendant(
  of: find.byKey(ValueKey(key)),
  matching: find.byType(TextField),
);

Future<void> _open(WidgetTester tester, _World w, {double scale = 1}) async {
  await tester.pumpWidget(w.app(textScale: scale));
  await tester.pumpAndSettle();
}

/// Step 1 done: the phone is the only missing answer.
Future<void> _finishDetails(WidgetTester tester) async {
  await tester.enterText(
    _field('question-emergency_phone'),
    '+233 20 555 0142',
  );
  await tester.pumpAndSettle();
  await _next(tester);
}

ProviderContainer _container(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(RegistrationWizardScreen)),
);

RegistrationWizardController _controller(WidgetTester tester) =>
    _container(tester).read(registrationWizardProvider(_slug).notifier);

WizardState _state(WidgetTester tester) =>
    _container(tester).read(registrationWizardProvider(_slug));

Future<void> _scrollThrough(WidgetTester tester) async {
  final scrollables = find.byType(Scrollable);
  if (scrollables.evaluate().isEmpty) return;
  for (var i = 0; i < 8; i++) {
    await tester.drag(scrollables.first, const Offset(0, -300));
    await tester.pumpAndSettle();
  }
  expect(tester.takeException(), isNull);
}

/// Adds a person through the sheet (7.11).
Future<void> _addPerson(WidgetTester tester, String name, {String? age}) async {
  await _tapKey(tester, 'wizard-add-person');
  await tester.enterText(_field('participant-name'), name);
  if (age != null) await _tap(tester, find.text(age).last);
  await _tapKey(tester, 'participant-save');
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  group('Schedule (7.7)', () {
    testWidgets('day tabs switch the sessions', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: programScheduleRoute(_slug)));
      await tester.pumpAndSettle();
      expect(find.text('Arrival and check-in'), findsOneWidget);
      expect(find.text('With Dr. Baffour Jan'), findsOneWidget);
      expect(find.text('Main hall'), findsOneWidget);
      expect(find.text('Morning chants'), findsNothing);
      await _tapKey(tester, 'schedule-day-1');
      expect(find.text('Morning chants'), findsOneWidget);
      expect(find.text('Arrival and check-in'), findsNothing);
    });

    testWidgets('the programme page previews it and opens it', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/programs/$_slug'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('program-schedule-preview')),
        findsOneWidget,
      );
      expect(find.text('Opening sitting'), findsOneWidget);
      await _tapKey(tester, 'program-schedule-see-all');
      expect(find.byType(ProgramScheduleScreen), findsOneWidget);
    });

    testWidgets('Register opens the wizard', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/programs/$_slug'));
      await tester.pumpAndSettle();
      await _tapKey(tester, 'program-register');
      expect(find.byType(RegistrationWizardScreen), findsOneWidget);
      expect(find.text('Step 1 of 4 · Your details'), findsOneWidget);
    });
  });

  group('Step 1 · details (7.8)', () {
    testWidgets('renders each field type, prefilled from the record', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await _open(tester, w);
      // The booker, from their record (phone masked).
      expect(find.text('Ama Mensah'), findsOneWidget);
      expect(find.textContaining('From your JCF record'), findsOneWidget);
      expect(find.textContaining('••• •••'), findsOneWidget);
      // Text, prefilled from the last registration.
      expect(
        tester
            .widget<TextField>(_field('question-emergency_name'))
            .controller!
            .text,
        'Kofi Mensah',
      );
      // Yes/no, prefilled "Yes"; choice with its options.
      final yes = tester.widget<JcfChip>(
        find.byKey(const ValueKey('question-been_before-Yes')),
      );
      expect(yes.selected, isTrue);
      expect(
        find.byKey(const ValueKey('question-diet-Vegetarian')),
        findsOneWidget,
      );
      expect(find.text('Dietary needs (optional)'), findsOneWidget);
    });

    testWidgets('validates before moving on', (tester) async {
      _phone(tester);
      final w = _World();
      await _open(tester, w);
      await _next(tester);
      expect(find.text('Step 1 of 4 · Your details'), findsOneWidget);
      expect(find.text('Please answer this question.'), findsOneWidget);
      await tester.enterText(_field('question-emergency_phone'), 'abc');
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid phone number.'), findsOneWidget);
      await _finishDetails(tester);
      expect(find.text('Step 2 of 4 · Who’s attending?'), findsOneWidget);
    });

    testWidgets('the step is announced as "Step n of 4"', (tester) async {
      _phone(tester);
      final handle = tester.ensureSemantics();
      final w = _World();
      await _open(tester, w);
      expect(
        find.bySemanticsLabel(RegExp(r'^Step 1 of 4: Your details$')),
        findsOneWidget,
      );
      await _finishDetails(tester);
      expect(
        find.bySemanticsLabel(RegExp(r'^Step 2 of 4: Who’s attending\?$')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('back keeps the answers', (tester) async {
      _phone(tester);
      final w = _World();
      await _open(tester, w);
      await _finishDetails(tester);
      await _tapKey(tester, 'wizard-back');
      expect(find.text('Step 1 of 4 · Your details'), findsOneWidget);
      expect(
        tester
            .widget<TextField>(_field('question-emergency_phone'))
            .controller!
            .text,
        '+233 20 555 0142',
      );
    });
  });

  group('Step 2 · people (7.9–7.12)', () {
    testWidgets('just me is one person', (tester) async {
      _phone(tester);
      final w = _World();
      await _open(tester, w);
      await _finishDetails(tester);
      expect(find.textContaining('Places left: 12.'), findsOneWidget);
      expect(_state(tester).people.length, 1);
      expect(find.byKey(const ValueKey('wizard-add-person')), findsNothing);
    });

    testWidgets('add, edit and remove people, up to the limit', (tester) async {
      _phone(tester);
      final w = _World();
      await _open(tester, w);
      await _finishDetails(tester);
      // "Me and others" opens the sheet for person 2.
      await _tapKey(tester, 'wizard-with-others');
      expect(find.text('Person 2'), findsWidgets);
      await tester.enterText(_field('participant-name'), 'Kofi Mensah');
      await tester.enterText(_field('participant-relationship'), 'Husband');
      await _tapKey(tester, 'participant-save');
      expect(find.text('Kofi Mensah'), findsOneWidget);
      expect(find.text('Husband · Adult'), findsOneWidget);

      await _addPerson(tester, 'Esi Mensah', age: '13–17');
      expect(find.text('Esi Mensah'), findsOneWidget);
      expect(_state(tester).people.last.ageGroup, 'teen');
      // Max 3 for this programme (D-198).
      final add = tester.widget<JcfButton>(
        find.byKey(const ValueKey('wizard-add-person')),
      );
      expect(add.onPressed, isNull);
      expect(find.text('Up to 3 people per registration.'), findsOneWidget);

      // Edit.
      await _tapKey(tester, 'wizard-edit-person-2');
      await tester.enterText(_field('participant-name'), 'Esi A. Mensah');
      await _tapKey(tester, 'participant-save');
      expect(find.text('Esi A. Mensah'), findsOneWidget);

      // Remove.
      await _tapKey(tester, 'wizard-remove-person-1');
      expect(find.text('Kofi Mensah'), findsNothing);
      expect(_state(tester).people.length, 2);
      expect(
        tester
            .widget<JcfButton>(find.byKey(const ValueKey('wizard-add-person')))
            .onPressed,
        isNotNull,
      );
    });

    testWidgets('a person needs a name', (tester) async {
      _phone(tester);
      final w = _World();
      await _open(tester, w);
      await _finishDetails(tester);
      await _tapKey(tester, 'wizard-with-others');
      await _tapKey(tester, 'participant-save');
      expect(find.text('Enter a name.'), findsOneWidget);
    });

    testWidgets('options are chosen per person and priced live', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await _open(tester, w);
      await _finishDetails(tester);
      await _tapKey(tester, 'wizard-with-others');
      await tester.enterText(_field('participant-name'), 'Kofi Mensah');
      await _tapKey(tester, 'participant-save');
      expect(_money('GHS 1,000.00'), findsOneWidget); // 2 × 500
      await _tapKey(tester, 'wizard-option-2-person-1');
      expect(_state(tester).people[1].options, {'2'});
      expect(_state(tester).people[0].options, isEmpty);
      expect(
        [
          for (final (age, options) in w.repo.quotes.last.people)
            '$age:$options',
        ],
        ['adult:[]', 'adult:[2]'],
      );
      expect(_money('GHS 1,120.00'), findsOneWidget);
      // Shown on that person's card (D-204).
      expect(find.textContaining('Shuttle from Accra'), findsWidgets);
      expect(find.text('Adult · Shuttle from Accra'), findsOneWidget);
    });
  });

  group('Step 3 · stay (7.13, 7.14)', () {
    Future<void> toStay(WidgetTester tester, _World w) async {
      await _open(tester, w);
      await _finishDetails(tester);
      await _tapKey(tester, 'wizard-with-others');
      await tester.enterText(_field('participant-name'), 'Kofi Mensah');
      await _tapKey(tester, 'participant-save');
      await _addPerson(tester, 'Esi Mensah');
      await _next(tester);
    }

    testWidgets('rooms needed for the group, then choose', (tester) async {
      _phone(tester);
      final w = _World();
      await toStay(tester, w);
      expect(find.text('Step 3 of 4 · Where will you stay?'), findsOneWidget);
      expect(find.text('3 people → 2 rooms'), findsOneWidget); // twin
      expect(find.text('3 people → 3 rooms'), findsOneWidget); // private
      expect(find.text('3 rooms left'), findsOneWidget);
      // Nothing chosen: Review is refused.
      await _next(tester);
      expect(find.byKey(const ValueKey('wizard-stay-error')), findsOneWidget);
      await _tapKey(tester, 'wizard-tier-10');
      expect(_state(tester).tierId, '10');
      expect(_money('GHS 3,750.00'), findsOneWidget); // 3 × (500 + 750)
      await _next(tester);
      expect(find.text('Step 4 of 4 · Review and pay'), findsOneWidget);
    });

    testWidgets('a sold-out room offers its waitlist', (tester) async {
      _phone(tester);
      final w = _World();
      await toStay(tester, w);
      expect(find.text('Fully booked'), findsOneWidget);
      // Tapping the sold-out card does not choose it.
      await _tapKey(tester, 'wizard-tier-11');
      expect(_state(tester).tierId, isNull);
      await _tapKey(tester, 'wizard-waitlist-11');
      expect(w.repo.waitlist, [('11', true)]);
      expect(find.text('Leave the waitlist'), findsOneWidget);
      expect(find.textContaining('You’re on the waitlist'), findsOneWidget);
      await _tapKey(tester, 'wizard-waitlist-11');
      expect(w.repo.waitlist, [('11', true), ('11', false)]);
      expect(find.text('Notify me if one frees up'), findsOneWidget);
    });

    testWidgets('no rooms: the stay step is left out', (tester) async {
      _phone(tester);
      final w = _World()..repo.programJson = _programJson(withTiers: false);
      await _open(tester, w);
      expect(find.text('Step 1 of 3 · Your details'), findsOneWidget);
      await _finishDetails(tester);
      await _next(tester);
      expect(find.text('Step 3 of 3 · Review and pay'), findsOneWidget);
    });
  });

  group('Live cost summary (7.15)', () {
    testWidgets('the total follows the choices and opens the breakdown', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await _open(tester, w);
      expect(_money('GHS 500.00'), findsOneWidget);
      _controller(tester)
        ..setWithOthers(true)
        ..saveParticipant(const WizardParticipant(key: 1, fullName: 'Kofi'))
        ..selectTier('10')
        ..toggleOption(0, '2');
      await tester.pumpAndSettle();
      // 2 × 500 + 120 + 2 × 750
      expect(_money('GHS 2,620.00'), findsOneWidget);
      await _tapKey(tester, 'wizard-cost-bar');
      expect(find.byKey(const ValueKey('wizard-cost-sheet')), findsOneWidget);
      expect(_money('GHS 500.00 × 2 people'), findsOneWidget);
      expect(_money('GHS 120.00 × 1 person'), findsOneWidget);
      expect(_money('GHS 750.00 × 2 people · 1 room'), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('wizard-sheet-total')))
            .data,
        'GHS\u00a02,620.00',
      );
    });
  });

  group('Step 4 · review (7.16)', () {
    Future<void> toReview(WidgetTester tester, _World w) async {
      await _open(tester, w);
      await _finishDetails(tester);
      await _next(tester);
      await _tapKey(tester, 'wizard-tier-10');
      await _next(tester);
    }

    testWidgets('edit links go back to their step', (tester) async {
      _phone(tester);
      final w = _World();
      await toReview(tester, w);
      expect(find.text('Twin room · No options'), findsOneWidget);
      await _tap(
        tester,
        find.descendant(
          of: find.byKey(const ValueKey('review-people')),
          matching: find.text('Edit'),
        ),
      );
      expect(find.text('Step 2 of 4 · Who’s attending?'), findsOneWidget);
      await _next(tester);
      await _next(tester);
      await _tap(
        tester,
        find.descendant(
          of: find.byKey(const ValueKey('review-stay')),
          matching: find.text('Edit'),
        ),
      );
      expect(find.text('Step 3 of 4 · Where will you stay?'), findsOneWidget);
      await _next(tester);
      await _tap(
        tester,
        find.descendant(
          of: find.byKey(const ValueKey('review-details')),
          matching: find.text('Edit'),
        ),
      );
      expect(find.text('Step 1 of 4 · Your details'), findsOneWidget);
    });

    testWidgets('both agreements are required', (tester) async {
      _phone(tester);
      final w = _World();
      await toReview(tester, w);
      await _next(tester);
      expect(
        find.byKey(const ValueKey('review-consent-error')),
        findsOneWidget,
      );
      expect(w.repo.payloads, isEmpty);
      await _tapKey(tester, 'review-agree-guidelines');
      await _next(tester);
      expect(w.repo.payloads, isEmpty);
      // The guidelines and the standard policy read in a sheet.
      await _tapKey(tester, 'review-read-guidelines');
      expect(
        find.text('Keep noble silence from arrival to departure.'),
        findsOneWidget,
      );
      await _tap(tester, find.text('Done').last);
      await _tapKey(tester, 'review-read-policy');
      expect(find.textContaining('contact your centre'), findsOneWidget);
    });

    testWidgets('continue creates the registration, then hands off to '
        'the checkout', (tester) async {
      _phone(tester);
      final w = _World();
      await toReview(tester, w);
      await _tapKey(tester, 'review-agree-guidelines');
      await _tapKey(tester, 'review-agree-policy');
      expect(find.text('Continue to payment'), findsOneWidget);
      await _next(tester);

      final payload = w.repo.payloads.single;
      expect(payload['accommodation_tier_id'], '10');
      expect(payload['consent'], {
        'guidelines': true,
        'cancellation_policy': true,
      });
      expect(payload['answers'], {
        'emergency_name': 'Kofi Mensah',
        'emergency_phone': '+233 20 555 0142',
        'been_before': true,
      });
      final people = payload['participants'] as List;
      expect(people.single['full_name'], 'Ama Mensah');
      expect(people.single['email'], 'ama@example.com');

      // The checkout (7.17) starts the payment, not the wizard.
      expect(w.repo.initialized, isEmpty);
      expect(find.text('route:pay:JCF-2026-00142'), findsOneWidget);
    });

    testWidgets('a free programme registers straight away', (tester) async {
      _phone(tester);
      final w = _World()
        ..repo.programJson = _programJson(requiresPayment: false);
      await toReview(tester, w);
      expect(find.text('Step 4 of 4 · Review and register'), findsOneWidget);
      await _tapKey(tester, 'review-agree-guidelines');
      await _tapKey(tester, 'review-agree-policy');
      await _next(tester);
      expect(w.repo.initialized, isEmpty);
      expect(find.text('route:confirmed:JCF-2026-00142'), findsOneWidget);
    });

    for (final (code, step, text) in [
      (
        'rooms_sold_out',
        'Step 3 of 4 · Where will you stay?',
        'Not enough rooms of that type are left for your group. '
            'Choose another option.',
      ),
      (
        'full',
        'Step 2 of 4 · Who’s attending?',
        'This programme is full. Places held for unpaid registrations are '
            'released after 24 hours, so check again later.',
      ),
      (
        'too_many_people',
        'Step 2 of 4 · Who’s attending?',
        'At most 3 people per registration.',
      ),
      (
        'closed',
        'Step 4 of 4 · Review and pay',
        'Registration for this programme has closed.',
      ),
    ]) {
      testWidgets('"$code" returns to the step that can fix it', (
        tester,
      ) async {
        _phone(tester);
        final w = _World()..repo.registerError = RegistrationRefused(code);
        await toReview(tester, w);
        await _tapKey(tester, 'review-agree-guidelines');
        await _tapKey(tester, 'review-agree-policy');
        await _next(tester);
        expect(find.text(step), findsOneWidget);
        expect(find.byKey(const ValueKey('wizard-error')), findsOneWidget);
        expect(find.text(text), findsOneWidget);
        expect(w.repo.initialized, isEmpty);
      });
    }

    testWidgets('server answer errors return to step 1', (tester) async {
      _phone(tester);
      final w = _World()
        ..repo.registerError = const RegistrationInvalid(
          fields: {'emergency_phone': 'invalid'},
        );
      await toReview(tester, w);
      await _tapKey(tester, 'review-agree-guidelines');
      await _tapKey(tester, 'review-agree-policy');
      await _next(tester);
      expect(find.text('Step 1 of 4 · Your details'), findsOneWidget);
      expect(find.text('Some answers need another look.'), findsWidgets);
    });
  });

  group('Small phone, large text (320×568, 1.6)', () {
    for (final step in WizardStep.values) {
      testWidgets('${step.name} does not overflow', (tester) async {
        _phone(tester, width: 320, height: 568);
        final w = _World();
        await _open(tester, w, scale: 1.6);
        _controller(tester)
          ..setWithOthers(true)
          ..saveParticipant(
            const WizardParticipant(key: 1, fullName: 'Kofi Mensah'),
          )
          ..toggleOption(1, '2')
          ..selectTier('10')
          ..goTo(step);
        await tester.pumpAndSettle();
        await _scrollThrough(tester);
      });
    }

    testWidgets('the person sheet and the cost sheet do not overflow', (
      tester,
    ) async {
      _phone(tester, width: 320, height: 568);
      final w = _World();
      await _open(tester, w, scale: 1.6);
      _controller(tester)
        ..setWithOthers(true)
        ..goTo(WizardStep.people);
      await tester.pumpAndSettle();
      await _tapKey(tester, 'wizard-add-person');
      await _tap(
        tester,
        find.byKey(const ValueKey('participant-same-answers')),
      );
      await _scrollThrough(tester);
      Navigator.of(tester.element(find.byType(TextField).first)).pop();
      await tester.pumpAndSettle();
      await _tapKey(tester, 'wizard-cost-bar');
      await _scrollThrough(tester);
    });

    testWidgets('the schedule does not overflow', (tester) async {
      _phone(tester, width: 320, height: 568);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: programScheduleRoute(_slug), textScale: 1.6),
      );
      await tester.pumpAndSettle();
      await _scrollThrough(tester);
    });

    testWidgets('right to left', (tester) async {
      _phone(tester, width: 320, height: 568);
      final w = _World();
      await tester.pumpWidget(
        w.app(textScale: 1.6, direction: TextDirection.rtl),
      );
      await tester.pumpAndSettle();
      _controller(tester).goTo(WizardStep.stay);
      await tester.pumpAndSettle();
      await _scrollThrough(tester);
    });
  });
}
