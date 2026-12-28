// Testimonies from the JIVA API (`testimonies…`), read into the app's
// Testimony so the feed and the writer's screens stay as they are. JIVA's
// themes, statuses and name choices are upper-case; ids are strings. An
// anonymous testimony comes without an author.

import 'testimony_models.dart';

DateTime? _date(Object? raw) =>
    DateTime.tryParse(raw as String? ?? '')?.toLocal();

String _str(Object? raw) => raw is String ? raw : '';

/// A public testimony, or one of the writer's own (which adds its status,
/// name choice, the editor's suggestion and what may be done).
Testimony testimonyFromJiva(Map<String, dynamic> json) {
  final author = json['author_name'];
  return Testimony(
    id: '${json['id']}',
    title: _str(json['title']),
    body: _str(json['body']),
    theme: TestimonyTheme.parse(json['theme']),
    authorName: json['anonymous'] == true || author is! String || author.isEmpty
        ? null
        : author,
    centre: _str(json['centre']),
    publishedAt: _date(json['published_at']),
    healthNote: json['health_note'] as bool? ?? false,
    status: TestimonyStatus.parse(json['status'] ?? 'PUBLISHED'),
    nameDisplay: NameDisplay.parse(json['name_display']),
    websiteConsent: json['website_consent'] as bool? ?? false,
    submittedAt: _date(json['submitted_at']),
    suggestedBody: _str(json['suggested_body']),
    editorNote: _str(json['editor_note']),
    declineReason: _str(json['decline_reason']),
    canWithdraw: json['can_withdraw'] as bool? ?? false,
  );
}

List<Testimony> testimoniesFromJiva(Object? rows) => [
  for (final row in (rows as List? ?? const []))
    if (row is Map<String, dynamic>) testimonyFromJiva(row),
];
