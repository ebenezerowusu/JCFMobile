// Programmes and registrations from the JIVA API (`programmes…`,
// `registrations…`), read into the shapes the app's models already take, so
// the screens stay as they are.
//
// JIVA counts money in minor units (`*_minor`, pesewas); the app shows
// major units. Its kinds and statuses are upper case (RETREAT, CONFIRMED,
// ADULT); the app's are lower case. Ids are UUIDs.

/// Major units from JIVA's minor units, as the decimal strings the models
/// read ("650.00").
String _major(Object? minor) =>
    minor is num ? (minor / 100).toStringAsFixed(2) : '0.00';

String? _majorOrNull(Object? minor) => minor is num ? _major(minor) : null;

String _lower(Object? value) => '${value ?? ''}'.toLowerCase();

Map<String, dynamic> _map(Object? value) =>
    value is Map<String, dynamic> ? value : const {};

List<Map<String, dynamic>> _rows(Object? value) => [
  for (final row in value is List ? value : const [])
    if (row is Map<String, dynamic>) row,
];

/// One programme (a card or the full page) in the shape `Program.fromJson`
/// reads.
Map<String, dynamic> programJsonFromJiva(Map<String, dynamic> json) {
  final centre = json['centre'];
  return {
    'id': '${json['id']}',
    'slug': json['slug'] ?? '',
    'title': json['title'] ?? '',
    'year': json['year'] ?? 0,
    'audience': _lower(json['audience'] ?? 'PUBLIC'),
    'type': _lower(json['type'] ?? 'RETREAT'),
    'summary': json['summary'] ?? '',
    'description': json['description'] ?? '',
    'image_url': json['cover_image'] ?? '',
    'centre': centre is Map<String, dynamic>
        ? {
            'id': '${centre['id']}',
            'name': centre['name'] ?? '',
            'slug': centre['slug'] ?? '',
            'city': centre['city'] ?? '',
          }
        : null,
    'is_online': json['is_online'] ?? false,
    'is_featured': json['is_featured'] ?? false,
    'starts_on': json['starts_on'],
    'ends_on': json['ends_on'],
    'venue': json['venue'] ?? '',
    'location': json['location'] ?? '',
    'venue_address': json['venue_address'] ?? '',
    'latitude': json['latitude'],
    'longitude': json['longitude'],
    'requires_payment': json['requires_payment'] ?? false,
    'currency': json['currency'] ?? 'GHS',
    'from_price': _majorOrNull(json['from_price_minor']),
    'price_varies': json['price_varies'] ?? false,
    'state': json['state'] ?? '',
    'places_left': json['places_left'],
    'capacity': json['capacity'],
    'registration_opens_at': json['registration_opens_at'],
    'eligible': json['eligible'] ?? true,
    'registration_open': json['registration_open'] ?? true,
    'is_full': json['is_full'] ?? false,
    'max_people_per_registration': json['max_people_per_registration'] ?? 6,
    'my_registration_reference': json['my_registration_reference'],
    'whats_included': json['whats_included'] ?? const [],
    'free_cancellation_until': json['free_cancellation_until'],
    'form_schema': json['form_schema'] ?? const [],
    'guidelines_text': json['guidelines_text'] ?? '',
    'cancellation_policy_text': json['cancellation_policy_text'] ?? '',
    'session_count': json['session_count'] ?? 0,
    'online_link': json['online_link'] ?? '',
    'prefill': ?json['prefill'],
    'accommodation_tiers': [
      for (final t in _rows(json['tiers']))
        {
          'id': '${t['id']}',
          'name': t['name'] ?? '',
          'description': t['description'] ?? '',
          'price_per_person': _major(t['price_per_person_minor']),
          'beds_per_room': t['beds_per_room'] ?? 1,
          'total_rooms': t['total_rooms'] ?? 0,
          'rooms_available': t['rooms_available'] ?? 0,
          'is_sold_out': t['is_sold_out'] ?? false,
          'photo_url': t['photo'] ?? '',
          'on_waitlist': t['on_waitlist'] ?? false,
        },
    ],
    'cost_line_items': [
      for (final c in _rows(json['costs']))
        {
          'id': '${c['id']}',
          'label': c['label'] ?? '',
          'amount': _major(c['amount_minor']),
          'unit': _lower(c['unit'] ?? 'FLAT'),
          'is_optional': c['is_optional'] ?? false,
          'description': c['description'] ?? '',
          'age_groups': [
            for (final a in (c['age_groups'] as List? ?? const [])) _lower(a),
          ],
        },
    ],
  };
}

/// `GET programmes` ({items, total, page, size}) as a page of the shape
/// `Paginated.fromJson` reads; `next` is set while more pages remain.
Map<String, dynamic> programPageFromJiva(Map<String, dynamic> json) {
  final total = json['total'] as int? ?? 0;
  final page = json['page'] as int? ?? 1;
  final size = json['size'] as int? ?? 20;
  return {
    'count': total,
    'next': page * size < total ? 'page=${page + 1}' : null,
    'previous': page > 1 ? 'page=${page - 1}' : null,
    'results': [
      for (final row in _rows(json['items'])) programJsonFromJiva(row),
    ],
  };
}

/// The finder's facets: JIVA's type values are upper case.
Map<String, dynamic> programFacetsFromJiva(Map<String, dynamic> json) => {
  ...json,
  'types': [
    for (final row in _rows(json['types']))
      {...row, 'value': _lower(row['value'])},
  ],
};

/// The wizard's registration payload as JIVA takes it (`tier_id`).
Map<String, dynamic> registerBodyToJiva(Map<String, dynamic> payload) => {
  for (final e in payload.entries)
    if (e.key != 'accommodation_tier_id') e.key: e.value,
  'tier_id': ?payload['accommodation_tier_id'],
};

Map<String, dynamic> _line(Map<String, dynamic> row) => {
  'id': row['id'],
  'kind': row['kind'] ?? 'fee',
  'label': row['label'] ?? '',
  'unit_amount': _major(row['unit_amount_minor']),
  'quantity': row['quantity'] ?? 1,
  'amount': _major(row['amount_minor']),
  'rooms': row['rooms'] ?? 0,
};

/// The live cost summary in the shape `Quote.fromJson` reads.
Map<String, dynamic> quoteJsonFromJiva(Map<String, dynamic> json) => {
  'currency': json['currency'] ?? 'GHS',
  'people': json['people'] ?? 1,
  'rooms': json['rooms'] ?? 0,
  'total': _major(json['total_minor']),
  'lines': [for (final row in _rows(json['lines'])) _line(row)],
};

/// A registration (summary or detail) in the shape `RegistrationSummary`
/// and `RegistrationDetail.fromJson` read. The detail is also what the QR
/// cards cache, so it is kept whole.
Map<String, dynamic> registrationJsonFromJiva(Map<String, dynamic> json) {
  final programme = _map(json['programme']);
  final payment = json['payment'];
  return {
    'id': '${json['id']}',
    'reference': json['reference'] ?? '',
    'status': _lower(json['status'] ?? 'PENDING'),
    'program': {
      'id': '${programme['id'] ?? ''}',
      'slug': programme['slug'] ?? '',
      'title': programme['title'] ?? '',
      'starts_on': programme['starts_on'],
      'ends_on': programme['ends_on'],
      'venue_name': programme['venue'] ?? '',
      'venue_address': programme['venue_address'] ?? '',
      'location': programme['location'] ?? '',
      'latitude': programme['latitude'],
      'longitude': programme['longitude'],
      'image_url': programme['cover_image'] ?? '',
      'free_cancellation_until': programme['free_cancellation_until'],
      'before_you_go': programme['before_you_go'] ?? '',
    },
    'program_title': programme['title'] ?? '',
    'quantity': json['quantity'] ?? 1,
    'amount': _major(json['amount_minor']),
    'currency': json['currency'] ?? 'GHS',
    'tier_name': json['tier_name'] ?? '',
    'expires_at': json['expires_at'],
    'created_at': json['created_at'],
    'confirmed_at': json['confirmed_at'],
    'receipt_number': json['receipt_number'] ?? '',
    'attended': json['attended'] ?? false,
    if (json.containsKey('participants'))
      'participants': [
        for (final p in _rows(json['participants']))
          {...p, 'age_group': _lower(p['age_group'] ?? 'ADULT')},
      ],
    if (json.containsKey('rooms')) 'rooms': json['rooms'],
    if (json.containsKey('price_lines'))
      'price_lines': [for (final row in _rows(json['price_lines'])) _line(row)],
    if (json.containsKey('payment'))
      'payment': payment is Map<String, dynamic>
          ? {
              'paid_at': payment['paid_at'],
              'amount_paid': _majorOrNull(payment['amount_paid_minor']),
              'channel': payment['channel'] ?? '',
              'method': payment['method'] ?? '',
              // JIVA keeps no card or wallet digits.
              'last4': '',
            }
          : null,
    if (json.containsKey('receipt')) 'receipt': json['receipt'],
    if (json.containsKey('cancel_rule')) 'cancel_rule': json['cancel_rule'],
    if (json.containsKey('online_link')) 'online_link': json['online_link'],
  };
}

/// My registrations: `{results, counts}`.
Map<String, dynamic> myRegistrationsFromJiva(Map<String, dynamic> json) => {
  'counts': json['counts'] ?? const {},
  'results': [
    for (final row in _rows(json['results'])) registrationJsonFromJiva(row),
  ],
};

/// How a payment stands, in the shape `PaymentStatus.fromJson` reads.
Map<String, dynamic> paymentStatusFromJiva(Map<String, dynamic> json) {
  final payment = json['payment'];
  return {
    'reference': json['reference'] ?? '',
    'state': json['state'] ?? 'pending',
    'status': _lower(json['status']),
    'reason': json['reason'] ?? '',
    // JIVA does not pass on the provider's words or whether nothing was
    // taken: the app says nothing either way (D-231).
    'failure_message': '',
    'no_money_taken': false,
    'channel': json['channel'] ?? '',
    'amount': _major(json['amount_minor']),
    'currency': json['currency'] ?? 'GHS',
    'expires_at': json['expires_at'],
    'hold_active': json['hold_active'] ?? false,
    'receipt_number': json['receipt_number'] ?? '',
    'paystack_reference': json['order_reference'] ?? '',
    'payment': payment is Map<String, dynamic>
        ? {'channel': payment['channel'] ?? '', 'last4': ''}
        : null,
  };
}
