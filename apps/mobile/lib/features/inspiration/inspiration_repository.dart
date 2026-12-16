import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';

/// One day's inspiration from the JIVA API (`/v1/inspirations`): a quote,
/// its author and a short reflection, with an optional teaching to go deeper.
class Inspiration {
  const Inspiration({
    required this.id,
    required this.date,
    required this.quote,
    required this.author,
    required this.reflection,
    this.relatedTeachingSlug,
    this.relatedTeachingTopic,
  });

  /// The JIVA API's id (a UUID).
  final String id;
  final DateTime date;
  final String quote;
  final String author;
  final String reflection;
  final String? relatedTeachingSlug;
  final String? relatedTeachingTopic;

  factory Inspiration.fromJson(Map<String, dynamic> json) {
    final related = json['related_item'] as Map<String, dynamic>?;
    return Inspiration(
      id: json['id'].toString(),
      date: DateTime.parse(json['date'] as String),
      quote: json['quote'] as String? ?? '',
      author: json['author'] as String? ?? '',
      reflection: json['reflection'] as String? ?? '',
      relatedTeachingSlug: related?['slug'] as String?,
      relatedTeachingTopic: related?['title'] as String?,
    );
  }
}

/// The last week of inspirations for the home hero, newest first (today's,
/// or the latest earlier one, is the first slide). Guests see them too.
final inspirationRecentProvider = FutureProvider<List<Inspiration>>((
  ref,
) async {
  final dio = ref.watch(dioProvider);
  final res = await dio.get<List<dynamic>>(
    'inspirations',
    queryParameters: {'limit': 7},
  );
  return [
    for (final row in res.data ?? const [])
      Inspiration.fromJson(row as Map<String, dynamic>),
  ];
});

/// Today's inspiration, or the latest earlier one; null when there is none.
final inspirationTodayProvider = FutureProvider<Inspiration?>((ref) async {
  final dio = ref.watch(dioProvider);
  final res = await dio.get<Map<String, dynamic>>('inspirations/today');
  if (res.statusCode == 204 || res.data == null) return null;
  return Inspiration.fromJson(res.data!);
});
