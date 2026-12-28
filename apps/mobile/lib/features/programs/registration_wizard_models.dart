import 'package:flutter/foundation.dart';
import 'package:jcf_models/jcf_models.dart';

/// The registration wizard (designs 7.8–7.16): what the member is building
/// before it is sent, the live quote, and the schedule (7.7).

enum WizardStep { details, people, stay, review }

/// adult | teen | child, as the server stores them (D-13).
const ageGroups = ['adult', 'teen', 'child'];

/// One person in the registration. The booker is the first and cannot be
/// removed (D-199).
@immutable
class WizardParticipant {
  const WizardParticipant({
    required this.key,
    this.fullName = '',
    this.ageGroup = 'adult',
    this.relationship = '',
    this.phone = '',
    this.email = '',
    this.answers = const {},
    this.sameAnswersAsMe = true,
    this.options = const {},
  });

  /// A local id, stable while the person is edited.
  final int key;
  final String fullName;
  final String ageGroup;
  final String relationship;
  final String phone;
  final String email;

  /// Answers to the per-person questions (D-226).
  final Map<String, Object> answers;

  /// Copy the booker's per-person answers (not used for the booker).
  final bool sameAnswersAsMe;

  /// Add-on cost line ids this person chose (D-204).
  final Set<String> options;

  bool get hasName => fullName.trim().isNotEmpty;

  WizardParticipant copyWith({
    String? fullName,
    String? ageGroup,
    String? relationship,
    String? phone,
    String? email,
    Map<String, Object>? answers,
    bool? sameAnswersAsMe,
    Set<String>? options,
  }) => WizardParticipant(
    key: key,
    fullName: fullName ?? this.fullName,
    ageGroup: ageGroup ?? this.ageGroup,
    relationship: relationship ?? this.relationship,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    answers: answers ?? this.answers,
    sameAnswersAsMe: sameAnswersAsMe ?? this.sameAnswersAsMe,
    options: options ?? this.options,
  );

  /// The payload row; [answers] are already resolved ("same as me").
  Map<String, dynamic> toJson(Map<String, Object> answers) => {
    'full_name': fullName.trim(),
    'age_group': ageGroup,
    'relationship': relationship.trim(),
    if (phone.trim().isNotEmpty) 'phone': phone.trim(),
    if (email.trim().isNotEmpty) 'email': email.trim(),
    'answers': answers,
    'options': (options.toList()..sort()),
  };
}

/// Why the server said no, and the step that can fix it.
@immutable
class WizardError {
  const WizardError(this.code, this.step, {this.detail = ''});

  /// full | rooms_sold_out | too_many_people | closed | not_open |
  /// consent_required | invalid | invalid_options | network
  final String code;
  final WizardStep step;
  final String detail;
}

@immutable
class WizardState {
  const WizardState({
    this.started = false,
    this.step = WizardStep.details,
    this.answers = const {},
    this.withOthers = false,
    this.participants = const [],
    this.tierId,
    this.waitlist = const {},
    this.agreedGuidelines = false,
    this.agreedPolicy = false,
    this.showErrors = const {},
    this.submitting = false,
    this.error,
    this.serverFieldErrors = const {},
    this.serverParticipantErrors = const {},
    this.reference,
    this.payReference,
    this.doneReference,
  });

  final bool started;
  final WizardStep step;

  /// Programme-level answers and the booker's per-person answers.
  final Map<String, Object> answers;

  /// "Me and others" (7.9).
  final bool withOthers;
  final List<WizardParticipant> participants;
  final String? tierId;

  /// Waitlist changes made in this wizard, by tier id (7.14).
  final Map<String, bool> waitlist;
  final bool agreedGuidelines;
  final bool agreedPolicy;

  /// Steps whose problems are shown (after Continue was tried).
  final Set<WizardStep> showErrors;
  final bool submitting;
  final WizardError? error;
  final Map<String, String> serverFieldErrors;
  final Map<int, Map<String, String>> serverParticipantErrors;

  /// The registration, once created.
  final String? reference;

  /// Created and unpaid: the wizard leaves for the checkout (7.17).
  final String? payReference;

  /// Confirmed (free): the wizard leaves for the confirmation (7.22).
  final String? doneReference;

  /// Who is coming: the booker alone, or everyone added.
  List<WizardParticipant> get people => withOthers
      ? participants
      : participants.isEmpty
      ? const []
      : [participants.first];

  static const _unset = Object();

  WizardState copyWith({
    bool? started,
    WizardStep? step,
    Map<String, Object>? answers,
    bool? withOthers,
    List<WizardParticipant>? participants,
    Object? tierId = _unset,
    Map<String, bool>? waitlist,
    bool? agreedGuidelines,
    bool? agreedPolicy,
    Set<WizardStep>? showErrors,
    bool? submitting,
    Object? error = _unset,
    Map<String, String>? serverFieldErrors,
    Map<int, Map<String, String>>? serverParticipantErrors,
    Object? reference = _unset,
    Object? payReference = _unset,
    Object? doneReference = _unset,
  }) => WizardState(
    started: started ?? this.started,
    step: step ?? this.step,
    answers: answers ?? this.answers,
    withOthers: withOthers ?? this.withOthers,
    participants: participants ?? this.participants,
    tierId: identical(tierId, _unset) ? this.tierId : tierId as String?,
    waitlist: waitlist ?? this.waitlist,
    agreedGuidelines: agreedGuidelines ?? this.agreedGuidelines,
    agreedPolicy: agreedPolicy ?? this.agreedPolicy,
    showErrors: showErrors ?? this.showErrors,
    submitting: submitting ?? this.submitting,
    error: identical(error, _unset) ? this.error : error as WizardError?,
    serverFieldErrors: serverFieldErrors ?? this.serverFieldErrors,
    serverParticipantErrors:
        serverParticipantErrors ?? this.serverParticipantErrors,
    reference: identical(reference, _unset)
        ? this.reference
        : reference as String?,
    payReference: identical(payReference, _unset)
        ? this.payReference
        : payReference as String?,
    doneReference: identical(doneReference, _unset)
        ? this.doneReference
        : doneReference as String?,
  );
}

/// What the quote endpoint is asked (7.15). Equal requests share a quote.
@immutable
class QuoteRequest {
  const QuoteRequest({required this.slug, required this.people, this.tierId});

  final String slug;

  /// (age group, sorted option ids) per participant.
  final List<(String, List<String>)> people;
  final String? tierId;

  factory QuoteRequest.of(String slug, WizardState state) => QuoteRequest(
    slug: slug,
    people: [
      for (final p in state.people) (p.ageGroup, p.options.toList()..sort()),
    ],
    tierId: state.tierId,
  );

  Map<String, dynamic> toJson() => {
    'participants': [
      for (final (age, options) in people)
        {'age_group': age, 'options': options},
    ],
    'tier_id': ?tierId,
  };

  @override
  bool operator ==(Object other) =>
      other is QuoteRequest &&
      other.slug == slug &&
      other.tierId == tierId &&
      listEquals(
        [for (final (a, o) in other.people) '$a:${o.join(',')}'],
        [for (final (a, o) in people) '$a:${o.join(',')}'],
      );

  @override
  int get hashCode => Object.hash(
    slug,
    tierId,
    Object.hashAll([for (final (a, o) in people) '$a:${o.join(',')}']),
  );
}

num _num(Object? value) => switch (value) {
  num n => n,
  String s => num.tryParse(s) ?? 0,
  _ => 0,
};

/// One priced line: `fee`, `option` or `room`.
@immutable
class QuoteLine {
  const QuoteLine({
    required this.kind,
    required this.label,
    required this.unitAmount,
    required this.quantity,
    required this.amount,
    this.id,
    this.rooms = 0,
  });

  /// The cost line or tier id.
  final String? id;
  final String kind;
  final String label;
  final num unitAmount;
  final int quantity;
  final num amount;
  final int rooms;

  factory QuoteLine.fromJson(Map<String, dynamic> json) => QuoteLine(
    id: json['id'] == null ? null : '${json['id']}',
    kind: json['kind'] as String? ?? 'fee',
    label: json['label'] as String? ?? '',
    unitAmount: _num(json['unit_amount']),
    quantity: json['quantity'] as int? ?? 1,
    amount: _num(json['amount']),
    rooms: json['rooms'] as int? ?? 0,
  );
}

/// The server's price for the choices so far (7.15).
@immutable
class Quote {
  const Quote({
    required this.currency,
    required this.total,
    required this.lines,
    this.people = 1,
    this.rooms = 0,
  });

  final String currency;
  final num total;
  final List<QuoteLine> lines;
  final int people;
  final int rooms;

  factory Quote.fromJson(Map<String, dynamic> json) => Quote(
    currency: json['currency'] as String? ?? 'GHS',
    total: _num(json['total']),
    people: json['people'] as int? ?? 1,
    rooms: json['rooms'] as int? ?? 0,
    lines: [
      for (final row in json['lines'] as List<dynamic>? ?? const [])
        if (row is Map<String, dynamic>) QuoteLine.fromJson(row),
    ],
  );
}

/// One schedule item (7.7).
@immutable
class ScheduleSession {
  const ScheduleSession({
    required this.startTime,
    required this.title,
    this.endTime,
    this.leader = '',
    this.location = '',
  });

  /// "07:00" (24-hour, from the server).
  final String startTime;
  final String? endTime;
  final String title;
  final String leader;
  final String location;

  factory ScheduleSession.fromJson(Map<String, dynamic> json) =>
      ScheduleSession(
        startTime: json['start_time'] as String? ?? '',
        endTime: json['end_time'] as String?,
        title: json['title'] as String? ?? '',
        leader: json['leader'] as String? ?? '',
        location: json['location'] as String? ?? '',
      );
}

@immutable
class ScheduleDay {
  const ScheduleDay({required this.date, required this.sessions});

  final DateTime date;
  final List<ScheduleSession> sessions;
}

List<ScheduleDay> scheduleFromJson(Map<String, dynamic> json) => [
  for (final row in json['days'] as List<dynamic>? ?? const [])
    if (row is Map<String, dynamic> &&
        DateTime.tryParse(row['date'] as String? ?? '') != null)
      ScheduleDay(
        date: DateTime.parse(row['date'] as String),
        sessions: [
          for (final s in row['sessions'] as List<dynamic>? ?? const [])
            if (s is Map<String, dynamic>) ScheduleSession.fromJson(s),
        ],
      ),
];

/// The server refused the answers (`invalid`): by field name, and by
/// participant index.
class RegistrationInvalid implements Exception {
  const RegistrationInvalid({
    this.fields = const {},
    this.participants = const {},
  });

  final Map<String, String> fields;
  final Map<int, Map<String, String>> participants;

  factory RegistrationInvalid.fromJson(Map<dynamic, dynamic> json) {
    Map<String, String> strings(Object? value) => {
      if (value is Map)
        for (final e in value.entries) '${e.key}': '${e.value}',
    };
    final people = json['participants'];
    return RegistrationInvalid(
      fields: strings(json['fields']),
      participants: {
        if (people is Map)
          for (final e in people.entries)
            if (int.tryParse('${e.key}') != null)
              int.parse('${e.key}'): strings(e.value),
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Validation (the same rules as programs/form_schema.py)
// ---------------------------------------------------------------------------

final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
final _phone = RegExp(r'^\+?[0-9 ()\-]{6,20}$');

/// The error code for [value] in [field]: required, invalid, choice — or
/// null when it is fine.
String? questionError(FormField field, Object? value) {
  final empty = value == null || (value is String && value.trim().isEmpty);
  if (empty) return field.required ? 'required' : null;
  final text = '$value'.trim();
  switch (field.type) {
    case 'yes_no':
      return value is bool ? null : 'invalid';
    case 'number':
      return num.tryParse(text) == null ? 'number' : null;
    case 'email':
      return _email.hasMatch(text) ? null : 'email';
    case 'phone':
      return _phone.hasMatch(text) ? null : 'phone';
    case 'choice':
      return field.options.isEmpty || field.options.contains(text)
          ? null
          : 'choice';
  }
  return null;
}

String? emailError(String value) =>
    value.trim().isEmpty || _email.hasMatch(value.trim()) ? null : 'email';

/// The questions of [program] asked once, or of each person.
List<FormField> questionsOf(Program program, {required bool perPerson}) => [
  for (final f in program.formSchema)
    if (f.name.isNotEmpty && f.perPerson == perPerson) f,
];
