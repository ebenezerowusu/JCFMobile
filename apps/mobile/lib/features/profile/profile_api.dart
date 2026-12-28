// The profile from the JIVA API (`me/profile`, `me/preferences`,
// `me/changes`, `me/card`, `me/activity`), read into the app's models so the
// profile screens stay as they are.
//
// JIVA names fields in capitals (NAME, PHONE, CENTRE) and keeps a country
// as its code, sending its English name alongside; the app keeps its own
// field names and shows the name. Statuses and kinds come in capitals and
// are read in lower case.

import 'profile_models.dart';

/// App field → JIVA field.
const jivaProfileFields = {
  'full_name': 'NAME',
  'gender': 'GENDER',
  'date_of_birth': 'DATE_OF_BIRTH',
  'profession': 'PROFESSION',
  'residence': 'RESIDENCE',
  'hometown': 'HOMETOWN',
  'country': 'COUNTRY',
  'phone': 'PHONE',
  'telephone': 'TELEPHONE',
  'centre': 'CENTRE',
  'photo': 'PHOTO',
};

/// JIVA field (any case) → app field; unknown ones pass through lower-case.
String appProfileField(String jiva) {
  final upper = jiva.toUpperCase();
  for (final MapEntry(:key, :value) in jivaProfileFields.entries) {
    if (value == upper) return key;
  }
  return jiva.toLowerCase();
}

String _gender(Object? raw) => switch (raw) {
  'FEMALE' => 'Female',
  'MALE' => 'Male',
  _ => '',
};

/// The app's value as JIVA takes it.
String jivaProfileValue(String field, String value) =>
    field == 'gender' ? value.toUpperCase() : value;

String _s(Object? raw) => raw is String ? raw : '';

ProfileData profileFromJiva(Map<String, dynamic> json) {
  return ProfileData.fromJson({
    ...json,
    'full_name': json['name'],
    'gender': _gender(json['gender']),
    // The app shows and edits the name; JIVA takes either.
    'country': _s(json['country_name']).isNotEmpty
        ? json['country_name']
        : json['country'],
    'photos_enabled': json['photos_enabled'] == true,
    'pending_fields': [
      for (final f in (json['pending_fields'] as List? ?? const []))
        if (f is String) appProfileField(f),
    ],
    'pending_count': (json['pending_fields'] as List? ?? const []).length,
  });
}

ChangeRequest changeRequestFromJiva(Map<String, dynamic> json) =>
    ChangeRequest.fromJson({
      ...json,
      'status': _s(json['status']).toLowerCase(),
      'changes': [
        for (final c in (json['changes'] as List? ?? const []))
          if (c is Map<String, dynamic>) _change(c),
      ],
    });

Map<String, dynamic> _change(Map<String, dynamic> c) {
  final field = appProfileField(_s(c['field']));
  final before = _s(c['before']);
  final after = _s(c['after']);
  return {
    ...c,
    'field': field,
    'status': _s(c['status']).toLowerCase(),
    // Countries read by name; centres keep their ids beside their names.
    'before': switch (field) {
      'gender' => _gender(before),
      'country' => _s(c['before_label']),
      _ => before,
    },
    'after': switch (field) {
      'gender' => _gender(after),
      'country' => _s(c['after_label']),
      _ => after,
    },
    'before_label': field == 'centre' ? c['before_label'] : null,
    'after_label': field == 'centre' ? c['after_label'] : null,
  };
}

/// A JIVA 422 as the app's refusal: its first entry's code (or
/// `invalid_value`) and the app's name for the field.
ProfileRejected profileRejectedFromJiva(Object? data) {
  final detail = data is Map ? data['detail'] : null;
  final first = detail is List && detail.isNotEmpty && detail.first is Map
      ? detail.first as Map
      : const {};
  final field = _s(first['field']);
  return ProfileRejected(
    _s(first['code']).isNotEmpty ? _s(first['code']) : 'invalid_value',
    field: field.isEmpty || field == 'changes' || field == 'note'
        ? ''
        : appProfileField(field),
  );
}

/// `me/card` as the app's card.
MembershipCard cardFromJiva(Map<String, dynamic> json) =>
    MembershipCard.fromJson({
      ...json,
      'status': _s(json['status']).toLowerCase(),
      'revoked': false,
    });

/// One `me/activity` entry; JIVA ids are `<source>:<uuid>`.
ActivityItem activityFromJiva(Map<String, dynamic> json) =>
    ActivityItem.fromJson({
      ...json,
      'occurred_at': json['occurred_at'],
      'status': _s(json['status']).toLowerCase(),
    });
