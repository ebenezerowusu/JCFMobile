import 'wallpapers_repository.dart';

/// The JIVA API's wallpapers (`GET /v1/wallpapers`) and media kit
/// (`GET /v1/media-kit`) as the app's models. JIVA's upper-case values
/// (COSMIC, PHONE, LOGO) read as the app's lower-case ones; a wallpaper
/// for anyone but everyone reads as the members' audience.

WallpaperPage wallpaperPageFromJiva(Map<String, dynamic> json) => WallpaperPage(
  categories: [
    for (final row in _rows(json['categories']))
      WallpaperCategory(
        value: _lower(row['value']),
        label: row['label'] as String? ?? '',
        count: row['count'] as int? ?? 0,
      ),
  ],
  wallpapers: [for (final row in _rows(json['items'])) wallpaperFrom(row)],
  mediaKitAllowed: json['media_kit_allowed'] as bool? ?? false,
);

Wallpaper wallpaperFrom(Map<String, dynamic> json) {
  final sizes = json['sizes'] as Map<String, dynamic>? ?? const {};
  return Wallpaper(
    id: '${json['id'] ?? ''}',
    title: json['title'] as String? ?? '',
    category: _lower(json['category'] ?? 'COSMIC'),
    audience: json['visibility'] == 'PUBLIC' || json['visibility'] == null
        ? 'public'
        : 'members',
    thumbnailUrl: json['thumbnail'] as String? ?? '',
    sizes: {
      for (final e in sizes.entries)
        if (e.value is Map<String, dynamic>)
          e.key.toLowerCase(): WallpaperImage.fromJson(
            e.value as Map<String, dynamic>,
          ),
    },
  );
}

List<MediaKitAsset> mediaKitFromJiva(Object? rows) => [
  for (final row in _rows(rows))
    MediaKitAsset(
      id: '${row['id'] ?? ''}',
      title: row['title'] as String? ?? '',
      description: row['description'] as String? ?? '',
      kind: _lower(row['kind'] ?? 'LOGO'),
      fileUrl: row['file_url'] as String? ?? '',
      thumbnailUrl: row['thumbnail'] as String? ?? '',
      sizeBytes: row['size_bytes'] as int?,
    ),
];

Iterable<Map<String, dynamic>> _rows(Object? raw) =>
    (raw as List? ?? const []).cast<Map<String, dynamic>>();

String _lower(Object? value) => '${value ?? ''}'.toLowerCase();
