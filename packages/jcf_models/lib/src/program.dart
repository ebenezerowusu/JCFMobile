/// Ids are JIVA's UUIDs (older payloads sent numbers; both read as text).
/// DRF sends decimals as strings ("600.00"); older payloads sent numbers.
num _num(Object? value) => switch (value) {
  num n => n,
  String s => num.tryParse(s) ?? 0,
  _ => 0,
};

/// A program tier (accommodation option) as returned by the programs API.
class ProgramTier {
  const ProgramTier({
    required this.id,
    required this.name,
    required this.pricePerPerson,
    required this.roomsAvailable,
    required this.isSoldOut,
    this.description = '',
    this.bedsPerRoom = 1,
    this.totalRooms = 0,
    this.photoUrl = '',
    this.onWaitlist = false,
  });

  final String id;
  final String name;
  final num pricePerPerson;
  final int roomsAvailable;
  final bool isSoldOut;
  final String description;

  /// People sharing one room; a group takes ceil(people / beds) rooms.
  final int bedsPerRoom;

  /// 0 = unlimited.
  final int totalRooms;
  final String photoUrl;

  /// The signed-in reader waits for a room of this type (7.14).
  final bool onWaitlist;

  /// Rooms a group of [people] takes (D-200).
  int roomsNeeded(int people) =>
      ((people < 1 ? 1 : people) + bedsPerRoom - 1) ~/
      (bedsPerRoom < 1 ? 1 : bedsPerRoom);

  /// Enough rooms are left for a group of [people].
  bool hasRoomsFor(int people) =>
      !isSoldOut && (totalRooms == 0 || roomsAvailable >= roomsNeeded(people));

  factory ProgramTier.fromJson(Map<String, dynamic> json) => ProgramTier(
    id: '${json['id']}',
    name: json['name'] as String,
    pricePerPerson: _num(json['price_per_person']),
    roomsAvailable: json['rooms_available'] as int? ?? 0,
    isSoldOut: json['is_sold_out'] as bool? ?? false,
    description: json['description'] as String? ?? '',
    bedsPerRoom: json['beds_per_room'] as int? ?? 1,
    totalRooms: json['total_rooms'] as int? ?? 0,
    photoUrl: json['photo_url'] as String? ?? '',
    onWaitlist: json['on_waitlist'] as bool? ?? false,
  );
}

/// A program cost line item.
class CostLineItem {
  const CostLineItem({
    required this.id,
    required this.label,
    required this.amount,
    required this.unit,
    this.isOptional = false,
    this.description = '',
    this.ageGroups = const [],
  });

  final String id;
  final String label;
  final num amount;
  final String unit; // 'flat' | 'per_person'

  /// An add-on each participant may choose, e.g. the shuttle (D-220).
  final bool isOptional;
  final String description;

  /// Age groups charged; empty = everyone (D-221).
  final List<String> ageGroups;

  bool get perPerson => unit == 'per_person';

  factory CostLineItem.fromJson(Map<String, dynamic> json) => CostLineItem(
    id: '${json['id']}',
    label: json['label'] as String,
    amount: _num(json['amount']),
    unit: json['unit'] as String? ?? 'flat',
    isOptional: json['is_optional'] as bool? ?? false,
    description: json['description'] as String? ?? '',
    ageGroups: (json['age_groups'] as List<dynamic>? ?? const [])
        .whereType<String>()
        .toList(),
  );
}

/// A field definition in a program's dynamic registration form.
class FormField {
  const FormField({
    required this.name,
    required this.label,
    required this.type,
    required this.required,
    this.options = const [],
    this.perPerson = false,
    this.help = '',
  });

  final String name;
  final String label;

  /// text | textarea | number | email | phone | yes_no | choice (D-226).
  final String type;
  final bool required;

  /// The choices of a `choice` field.
  final List<String> options;

  /// Asked of every participant, not once per registration.
  final bool perPerson;
  final String help;

  factory FormField.fromJson(Map<String, dynamic> json) => FormField(
    name: json['name'] as String? ?? '',
    label: json['label'] as String? ?? '',
    type: json['type'] as String? ?? 'text',
    required: json['required'] as bool? ?? false,
    options: (json['options'] as List<dynamic>? ?? const [])
        .map((e) => '$e')
        .toList(),
    perPerson: json['per_person'] as bool? ?? false,
    help: json['help'] as String? ?? '',
  );
}

/// The hosting centre of a programme (null = foundation-wide).
class ProgramCentre {
  const ProgramCentre({
    required this.id,
    required this.name,
    this.slug = '',
    this.city = '',
  });

  final String id;
  final String name;
  final String slug;
  final String city;

  factory ProgramCentre.fromJson(Map<String, dynamic> json) => ProgramCentre(
    id: '${json['id'] ?? ''}',
    name: json['name'] as String? ?? '',
    slug: json['slug'] as String? ?? '',
    city: json['city'] as String? ?? '',
  );
}

double? _double(Object? value) => switch (value) {
  num n => n.toDouble(),
  String s => double.tryParse(s),
  _ => null,
};

DateTime? _dateTime(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;

/// A program (event/retreat) — list + detail.
class Program {
  const Program({
    required this.id,
    required this.slug,
    required this.title,
    required this.year,
    required this.audience,
    required this.requiresPayment,
    required this.currency,
    this.description = '',
    this.venue = '',
    this.location = '',
    this.startsOn,
    this.endsOn,
    this.imageUrl = '',
    this.registrationOpen = true,
    this.tiers = const [],
    this.costLineItems = const [],
    this.formSchema = const [],
    this.isFull = false,
    this.maxPeoplePerRegistration = 6,
    this.myRegistrationReference,
    this.type = 'retreat',
    this.summary = '',
    this.centre,
    this.isOnline = false,
    this.isFeatured = false,
    this.fromPrice,
    this.priceVaries = false,
    this.state = '',
    this.placesLeft,
    this.capacity,
    this.eligible = true,
    this.whatsIncluded = const [],
    this.venueAddress = '',
    this.latitude,
    this.longitude,
    this.registrationOpensAt,
    this.onlineLink = '',
    this.freeCancellationUntil,
    this.guidelinesText = '',
    this.cancellationPolicyText = '',
    this.sessionCount = 0,
    this.prefill = const {},
  });

  final String id;
  final String slug;
  final String title;
  final int year;
  final String audience; // public | members | students
  final bool requiresPayment;
  final String currency;
  final String description;
  final String venue;
  final String location;
  final String? startsOn;
  final String? endsOn;
  final String imageUrl;
  final bool registrationOpen;
  final List<ProgramTier> tiers;
  final List<CostLineItem> costLineItems;
  final List<FormField> formSchema;

  /// No seats left (confirmed people plus unpaid 24-hour holds).
  final bool isFull;

  /// Most people one registration may include (D-198).
  final int maxPeoplePerRegistration;

  /// The signed-in member's live registration for this programme, if any.
  final String? myRegistrationReference;

  /// retreat | course | workshop | gathering (D-215).
  final String type;
  final String summary;
  final ProgramCentre? centre;
  final bool isOnline;
  final bool isFeatured;

  /// The lowest total for one person (D-216); null from an older server.
  final num? fromPrice;

  /// More than one accommodation choice: the app says "from".
  final bool priceVaries;

  /// For the caller: open | opening_soon | closed | full | registered
  /// (empty from an older server).
  final String state;

  /// People who can still join; null when there is no limit.
  final int? placesLeft;
  final int? capacity;

  /// The caller may register (their tier opens the audience).
  final bool eligible;
  final List<String> whatsIncluded;
  final String venueAddress;
  final double? latitude;
  final double? longitude;
  final DateTime? registrationOpensAt;

  /// Only sent once the caller's place is confirmed.
  final String onlineLink;

  /// Paid places may be cancelled in the app until then (D-209).
  final DateTime? freeCancellationUntil;

  /// What people agree to on the review step (D-225).
  final String guidelinesText;
  final String cancellationPolicyText;

  /// Schedule items (7.7); 0 = no schedule yet.
  final int sessionCount;

  /// The signed-in reader's starting details (7.8): full_name, phone,
  /// email and answers.
  final Map<String, dynamic> prefill;

  /// Where it is, shortest first: the centre's city, the location, the venue.
  String get place {
    final city = centre?.city ?? '';
    if (city.isNotEmpty) return city;
    return location.isNotEmpty ? location : venue;
  }

  factory Program.fromJson(Map<String, dynamic> json) => Program(
    id: '${json['id']}',
    slug: json['slug'] as String,
    title: json['title'] as String,
    year: json['year'] as int? ?? 0,
    audience: json['audience'] as String? ?? 'public',
    requiresPayment: json['requires_payment'] as bool? ?? false,
    currency: json['currency'] as String? ?? 'GHS',
    description: json['description'] as String? ?? '',
    venue: json['venue'] as String? ?? '',
    location: json['location'] as String? ?? '',
    startsOn: json['starts_on'] as String?,
    endsOn: json['ends_on'] as String?,
    imageUrl: json['image_url'] as String? ?? '',
    registrationOpen: json['registration_open'] as bool? ?? true,
    tiers: (json['accommodation_tiers'] as List<dynamic>? ?? [])
        .map((e) => ProgramTier.fromJson(e as Map<String, dynamic>))
        .toList(),
    costLineItems: (json['cost_line_items'] as List<dynamic>? ?? [])
        .map((e) => CostLineItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    formSchema: (json['form_schema'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(FormField.fromJson)
        .toList(),
    isFull: json['is_full'] as bool? ?? false,
    maxPeoplePerRegistration: json['max_people_per_registration'] as int? ?? 6,
    myRegistrationReference: json['my_registration_reference'] as String?,
    type: json['type'] as String? ?? 'retreat',
    summary: json['summary'] as String? ?? '',
    centre: json['centre'] is Map<String, dynamic>
        ? ProgramCentre.fromJson(json['centre'] as Map<String, dynamic>)
        : null,
    isOnline: json['is_online'] as bool? ?? false,
    isFeatured: json['is_featured'] as bool? ?? false,
    fromPrice: json['from_price'] == null ? null : _num(json['from_price']),
    priceVaries: json['price_varies'] as bool? ?? false,
    state: json['state'] as String? ?? '',
    placesLeft: json['places_left'] as int? ?? json['seats_left'] as int?,
    capacity: json['capacity'] as int?,
    eligible: json['eligible'] as bool? ?? true,
    whatsIncluded: (json['whats_included'] as List<dynamic>? ?? [])
        .whereType<String>()
        .toList(),
    venueAddress: json['venue_address'] as String? ?? '',
    latitude: _double(json['latitude']),
    longitude: _double(json['longitude']),
    registrationOpensAt: _dateTime(json['registration_opens_at']),
    onlineLink: json['online_link'] as String? ?? '',
    freeCancellationUntil: _dateTime(json['free_cancellation_until']),
    guidelinesText: json['guidelines_text'] as String? ?? '',
    cancellationPolicyText: json['cancellation_policy_text'] as String? ?? '',
    sessionCount: json['session_count'] as int? ?? 0,
    prefill: json['prefill'] is Map<String, dynamic>
        ? json['prefill'] as Map<String, dynamic>
        : const {},
  );
}

/// A member's registration for a program.
class Registration {
  const Registration({
    required this.id,
    required this.reference,
    required this.programTitle,
    required this.quantity,
    required this.amount,
    required this.currency,
    required this.status,
    this.qrUrl = '',
  });

  final String id;
  final String reference;
  final String programTitle;
  final int quantity;
  final num amount;
  final String currency;
  final String status; // pending | confirmed | cancelled | expired
  final String qrUrl;

  bool get isConfirmed => status == 'confirmed';

  factory Registration.fromJson(Map<String, dynamic> json) => Registration(
    id: '${json['id']}',
    reference: json['reference'] as String? ?? '',
    programTitle: json['program_title'] as String? ?? '',
    quantity: json['quantity'] as int? ?? 1,
    amount: _num(json['amount']),
    currency: json['currency'] as String? ?? 'GHS',
    status: json['status'] as String? ?? 'pending',
    qrUrl: json['qr_url'] as String? ?? '',
  );
}
