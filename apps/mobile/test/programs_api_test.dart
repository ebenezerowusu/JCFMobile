import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jcf_mobile/features/payments/payment_models.dart';
import 'package:jcf_mobile/features/programs/program_discover_models.dart';
import 'package:jcf_mobile/features/programs/programs_repository.dart';
import 'package:jcf_mobile/features/programs/registration_models.dart';
import 'package:jcf_mobile/features/programs/registration_wizard_models.dart';

/// Programmes and registrations read the JIVA API (`programmes…`,
/// `registrations…`). These check the paths called, what is sent, and how
/// JIVA's answers (minor units, upper-case kinds, UUIDs) read.

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.routes);

  final Map<String, (int, Object)> routes;
  final calls = <String>[];
  final bodies = <String, Object?>{};
  final queries = <String, Map<String, dynamic>>{};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final key =
        '${options.method} ${options.uri.path.replaceFirst('/v1/', '')}';
    calls.add(key);
    queries[key] = options.queryParameters;
    bodies[key] = options.data;
    final route = routes[key];
    if (route == null) return ResponseBody.fromString('{}', 404);
    return ResponseBody.fromString(
      jsonEncode(route.$2),
      route.$1,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

ProgramsRepository _repo(_FakeAdapter adapter) => ProgramsRepository(
  Dio(BaseOptions(baseUrl: 'https://api.test/v1/'))
    ..httpClientAdapter = adapter,
);

const _pid = '019b4e2a-6c1d-7a43-9f0e-2d5b8c7a1e31';
const _tier = '019b4e2a-6c1d-7a43-9f0e-2d5b8c7a1e32';
const _cost = '019b4e2a-6c1d-7a43-9f0e-2d5b8c7a1e33';

Map<String, dynamic> _programme() => {
  'id': _pid,
  'slug': 'harmattan-2027',
  'title': 'Harmattan Retreat',
  'year': 2027,
  'type': 'RETREAT',
  'audience': 'MEMBERS',
  'summary': 'Three days of silence.',
  'cover_image': 'https://images.test/h.jpg',
  'centre': {
    'id': '019b4e2a-0000-7a43-9f0e-2d5b8c7a1e31',
    'slug': 'accra',
    'name': 'Accra',
    'city': 'Accra',
  },
  'is_online': false,
  'is_featured': true,
  'starts_on': '2027-01-10',
  'ends_on': '2027-01-12',
  'venue': 'Aburi Retreat House',
  'location': 'Aburi',
  'venue_address': 'Aburi Road',
  'requires_payment': true,
  'currency': 'GHS',
  'from_price_minor': 125000,
  'price_varies': true,
  'state': 'open',
  'places_left': 12,
  'capacity': 40,
  'registration_opens_at': null,
  'registration_closes_at': null,
  'eligible': true,
  'description': 'Long text',
  'whats_included': ['Meals'],
  'latitude': 5.8,
  'longitude': -0.1,
  'max_people_per_registration': 4,
  'free_cancellation_until': '2027-01-01T00:00:00Z',
  'registration_open': true,
  'is_full': false,
  'form_schema': [
    {'name': 'diet', 'label': 'Diet', 'type': 'text', 'per_person': true},
  ],
  'tiers': [
    {
      'id': _tier,
      'name': 'Twin room',
      'description': '',
      'photo': null,
      'price_per_person_minor': 75000,
      'beds_per_room': 2,
      'total_rooms': 10,
      'rooms_available': 3,
      'is_sold_out': false,
      'on_waitlist': false,
    },
  ],
  'costs': [
    {
      'id': _cost,
      'label': 'Shuttle',
      'amount_minor': 12000,
      'unit': 'PER_PERSON',
      'is_optional': true,
      'description': 'Sat 6:00 AM',
      'age_groups': ['ADULT', 'TEEN'],
    },
  ],
  'guidelines_text': 'Keep silence.',
  'cancellation_policy_text': '',
  'before_you_go': '',
  'session_count': 3,
  'my_registration_reference': null,
  'prefill': {
    'full_name': 'Ama Mensah',
    'phone': '',
    'email': 'ama@example.com',
    'answers': <String, dynamic>{},
  },
  'online_link': '',
};

Map<String, dynamic> _registration({String status = 'CONFIRMED'}) => {
  'id': '019b4e2a-6c1d-7a43-9f0e-2d5b8c7a1e40',
  'reference': 'REG-2027-00001',
  'status': status,
  'programme': {
    'id': _pid,
    'slug': 'harmattan-2027',
    'title': 'Harmattan Retreat',
    'starts_on': '2027-01-10',
    'ends_on': '2027-01-12',
    'venue': 'Aburi Retreat House',
    'venue_address': '',
    'location': 'Aburi',
    'latitude': null,
    'longitude': null,
    'cover_image': null,
    'free_cancellation_until': null,
    'before_you_go': 'Bring a shawl.',
  },
  'quantity': 2,
  'amount_minor': 174000,
  'currency': 'GHS',
  'tier_name': 'Twin room',
  'expires_at': null,
  'created_at': '2026-12-28T10:00:00Z',
  'confirmed_at': '2026-12-28T10:05:00Z',
  'receipt_number': 'R-2026-00001',
  'attended': false,
  'participants': [
    {
      'position': 1,
      'full_name': 'Ama Mensah',
      'age_group': 'ADULT',
      'relationship': 'self',
      'code': 'REG-2027-00001-1',
      'addons': ['Shuttle'],
      'checked_in_at': null,
    },
    {
      'position': 2,
      'full_name': 'Kofi Mensah',
      'age_group': 'CHILD',
      'relationship': 'child',
      'code': 'REG-2027-00001-2',
      'addons': <String>[],
      'checked_in_at': '2027-01-10T08:00:00Z',
    },
  ],
  'rooms': {'tier_name': 'Twin room', 'beds_per_room': 2, 'count': 1},
  'price_lines': [
    {
      'kind': 'room',
      'id': _tier,
      'label': 'Twin room',
      'unit_amount_minor': 75000,
      'quantity': 2,
      'amount_minor': 150000,
      'rooms': 1,
    },
  ],
  'payment': {
    'paid_at': '2026-12-28T10:05:00Z',
    'amount_paid_minor': 174000,
    'channel': 'mobile_money',
    'method': 'Mobile money',
  },
  'receipt': {
    'number': 'R-2026-00001',
    'pdf_path': 'registrations/REG-2027-00001/receipt.pdf',
  },
  'cancel_rule': 'contact_centre',
  'online_link': '',
};

void main() {
  test('programmes list, facets and detail read from JIVA', () async {
    final adapter = _FakeAdapter({
      'GET programmes': (
        200,
        {
          'items': [_programme()],
          'total': 21,
          'page': 1,
          'size': 20,
        },
      ),
      'GET programmes/facets': (
        200,
        {
          'types': [
            {'value': 'RETREAT', 'label': 'Retreat', 'count': 1},
          ],
          'cities': [
            {'value': 'Accra', 'label': 'Accra', 'count': 1},
          ],
          'online_count': 0,
          'total': 1,
        },
      ),
      'GET programmes/harmattan-2027': (200, _programme()),
    });
    final repo = _repo(adapter);
    final page = await repo.list(
      const ProgramQuery(types: {'retreat'}, featured: true),
    );
    expect(page.count, 21);
    expect(page.next, isNotNull);
    expect(adapter.queries['GET programmes'], {
      'type': 'retreat',
      'featured': 'true',
    });
    final card = page.results.single;
    expect(card.id, _pid);
    expect(card.type, 'retreat');
    expect(card.audience, 'members');
    expect(card.fromPrice, 1250);
    expect(card.imageUrl, 'https://images.test/h.jpg');
    expect(card.centre!.city, 'Accra');

    final facets = await repo.facets();
    expect(facets.types.single.value, 'retreat');

    final detail = await repo.detail('harmattan-2027');
    expect(detail.tiers.single.id, _tier);
    expect(detail.tiers.single.pricePerPerson, 750);
    expect(detail.costLineItems.single.id, _cost);
    expect(detail.costLineItems.single.perPerson, isTrue);
    expect(detail.costLineItems.single.ageGroups, ['adult', 'teen']);
    expect(detail.prefill['full_name'], 'Ama Mensah');
    expect(detail.maxPeoplePerRegistration, 4);
  });

  test('registering, quoting and the waitlist send what JIVA takes', () async {
    final adapter = _FakeAdapter({
      'POST programmes/harmattan-2027/register': (
        201,
        {
          'requires_payment': true,
          'registration': _registration(status: 'PENDING'),
        },
      ),
      'POST programmes/harmattan-2027/quote': (
        200,
        {
          'currency': 'GHS',
          'people': 2,
          'rooms': 1,
          'total_minor': 174000,
          'lines': [
            {
              'kind': 'option',
              'id': _cost,
              'label': 'Shuttle',
              'unit_amount_minor': 12000,
              'quantity': 2,
              'amount_minor': 24000,
              'rooms': null,
            },
          ],
        },
      ),
      'PUT programmes/harmattan-2027/tiers/$_tier/waitlist': (
        200,
        {'tier_id': _tier, 'on_waitlist': true},
      ),
    });
    final repo = _repo(adapter);
    final result = await repo.register('harmattan-2027', {
      'answers': <String, dynamic>{},
      'participants': <Object>[],
      'accommodation_tier_id': _tier,
      'consent': {'guidelines': true, 'cancellation_policy': true},
    });
    expect(result.requiresPayment, isTrue);
    expect(result.registration.reference, 'REG-2027-00001');
    expect(result.registration.status, 'pending');
    expect(result.registration.amount, 1740);
    final sent =
        adapter.bodies['POST programmes/harmattan-2027/register']! as Map;
    expect(sent['tier_id'], _tier);
    expect(sent.containsKey('accommodation_tier_id'), isFalse);

    final quote = await repo.quote(
      const QuoteRequest(
        slug: 'harmattan-2027',
        people: [
          ('adult', [_cost]),
          ('child', [_cost]),
        ],
        tierId: _tier,
      ),
    );
    expect(quote.total, 1740);
    expect(quote.lines.single.id, _cost);
    expect(quote.lines.single.amount, 240);

    await repo.setWaitlist('harmattan-2027', _tier, join: true, people: 2);
    expect(
      adapter.calls.last,
      'PUT programmes/harmattan-2027/tiers/$_tier/waitlist',
    );
  });

  test('refusals carry their code', () async {
    final adapter = _FakeAdapter({
      'POST programmes/full-2027/register': (
        409,
        {'code': 'full', 'detail': 'This programme is full.'},
      ),
      'POST programmes/bad-2027/register': (
        422,
        {
          'code': 'invalid',
          'detail': 'Some answers need another look.',
          'fields': {'diet': 'choice'},
          'participants': {
            '1': {'full_name': 'required'},
          },
        },
      ),
      'POST registrations/REG-2027-00001/cancel': (
        403,
        {'code': 'contact_centre', 'detail': 'Free cancellation has ended.'},
      ),
    });
    final repo = _repo(adapter);
    await expectLater(
      repo.register('full-2027', const {}),
      throwsA(isA<RegistrationRefused>().having((e) => e.code, 'code', 'full')),
    );
    await expectLater(
      repo.register('bad-2027', const {}),
      throwsA(
        isA<RegistrationInvalid>()
            .having((e) => e.fields, 'fields', {'diet': 'choice'})
            .having((e) => e.participants[1], 'participant 1', {
              'full_name': 'required',
            }),
      ),
    );
    await expectLater(
      repo.cancel('REG-2027-00001'),
      throwsA(
        isA<RegistrationRefused>().having(
          (e) => e.code,
          'code',
          'contact_centre',
        ),
      ),
    );
  });

  test('my registrations, a registration and paying read from JIVA', () async {
    final adapter = _FakeAdapter({
      'GET registrations': (
        200,
        {
          'results': [_registration()],
          'counts': {'upcoming': 1, 'past': 3},
        },
      ),
      'GET registrations/REG-2027-00001': (200, _registration()),
      'POST registrations/REG-2027-00001/pay': (
        200,
        {
          'order_reference': 'JIVA-ABC',
          'checkout_url': 'https://checkout.paystack.com/jiva-abc',
          'return_url': 'jiva://payments/done',
          'amount_minor': 174000,
          'currency': 'GHS',
          'expires_at': null,
        },
      ),
      'GET registrations/REG-2027-00001/payment': (
        200,
        {
          'reference': 'REG-2027-00001',
          'state': 'confirmed',
          'status': 'CONFIRMED',
          'reason': '',
          'channel': 'mobile_money',
          'amount_minor': 174000,
          'currency': 'GHS',
          'expires_at': null,
          'hold_active': false,
          'receipt_number': 'R-2026-00001',
          'order_reference': 'JIVA-ABC',
          'payment': {
            'paid_at': '2026-12-28T10:05:00Z',
            'amount_paid_minor': 174000,
            'channel': 'mobile_money',
            'method': 'Mobile money',
          },
        },
      ),
      'POST registrations/REG-2027-00001/verify': (200, _registration()),
    });
    final repo = _repo(adapter);
    final mine = await repo.mine('upcoming');
    expect(adapter.queries['GET registrations'], {'when': 'upcoming'});
    expect((mine.upcomingCount, mine.pastCount), (1, 3));
    expect(mine.results.single.status, RegistrationStatus.confirmed);
    expect(mine.results.single.amount, 1740);

    final detail = await repo.registration('REG-2027-00001');
    expect(detail.program.venueName, 'Aburi Retreat House');
    expect(detail.program.beforeYouGo, 'Bring a shawl.');
    expect(detail.participants.map((p) => p.ageGroup), ['adult', 'child']);
    expect(detail.participants.last.checkedIn, isTrue);
    expect(detail.priceLines.single.amount, 1500);
    expect(detail.payment!.amountPaid, 1740);
    expect(detail.cancelRule, CancelRule.contactCentre);
    expect(detail.roomCount, 1);
    // The cached copy reads back the same.
    expect(RegistrationDetail.fromJson(detail.json).participants.length, 2);

    final checkout = await repo.initializePayment(
      'REG-2027-00001',
      channel: PaymentChannel.card,
    );
    expect(checkout.authorizationUrl, 'https://checkout.paystack.com/jiva-abc');
    expect(checkout.callbackUrl, 'jiva://payments/done');
    expect(checkout.reference, 'JIVA-ABC');
    expect(adapter.bodies['POST registrations/REG-2027-00001/pay'], {
      'channel': 'card',
    });

    final status = await repo.paymentStatus('REG-2027-00001');
    expect(status.state, PaymentState.confirmed);
    expect(status.amount, 1740);
    expect(status.receiptNumber, 'R-2026-00001');

    final verified = await repo.verify('REG-2027-00001');
    expect(verified.isConfirmed, isTrue);
    expect(
      adapter.calls.where((c) => c.contains('/') && c.endsWith('/')),
      isEmpty,
    );
  });
}
