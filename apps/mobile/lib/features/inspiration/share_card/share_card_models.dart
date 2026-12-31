import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../inspiration_detail_repository.dart';

const _assetRoot = 'assets/images/daily_inspiration_share_card';

/// The artwork this release ships with, by design and format. Staff switch
/// designs on and off in the JIVA console and can upload artwork, which
/// replaces these and adds designs of their own; a design (or format) with
/// neither is left out.
const bundledShareArtwork = {
  'cosmic': {ShareCardFormat.square, ShareCardFormat.story},
  'dawn': {ShareCardFormat.square},
  'stillness': {ShareCardFormat.square},
  'light': {ShareCardFormat.square},
};

/// The design that puts the inspiration's own photo above a white band with
/// the words. It needs no bundled artwork, only a photo: JIVA offers it (and
/// chooses it first) when the inspiration has one.
const photoTemplateId = 'photo';

enum ShareCardFormat {
  square,
  story;

  /// Export pixel size; the preview uses the same ratio at screen scale.
  Size get exportSize => switch (this) {
    ShareCardFormat.square => const Size(1080, 1080),
    ShareCardFormat.story => const Size(1080, 1920),
  };

  double get aspectRatio => switch (this) {
    ShareCardFormat.square => 1,
    ShareCardFormat.story => 9 / 16,
  };

  String get id => name;
}

enum ShareCardTextAlignment {
  start,
  center,
  end;

  /// Resolved through Directionality, so RTL mirrors automatically.
  TextAlign get textAlign => switch (this) {
    ShareCardTextAlignment.start => TextAlign.start,
    ShareCardTextAlignment.center => TextAlign.center,
    ShareCardTextAlignment.end => TextAlign.end,
  };

  CrossAxisAlignment get crossAxis => switch (this) {
    ShareCardTextAlignment.start => CrossAxisAlignment.start,
    ShareCardTextAlignment.center => CrossAxisAlignment.center,
    ShareCardTextAlignment.end => CrossAxisAlignment.end,
  };
}

enum ShareCardTextColorMode { light, dark }

enum ShareCardTextSize {
  small,
  medium,
  large;

  /// Export font size in px for the excerpt, per the design's ranges.
  double quoteSize(ShareCardFormat format) => switch ((this, format)) {
    (ShareCardTextSize.small, ShareCardFormat.square) => 48,
    (ShareCardTextSize.medium, ShareCardFormat.square) => 60,
    (ShareCardTextSize.large, ShareCardFormat.square) => 72,
    (ShareCardTextSize.small, ShareCardFormat.story) => 52,
    (ShareCardTextSize.medium, ShareCardFormat.story) => 64,
    (ShareCardTextSize.large, ShareCardFormat.story) => 78,
  };

  /// The photo design's excerpt: quieter type in the white band, as in the
  /// Foundation's own posts.
  double photoQuoteSize(ShareCardFormat format) => switch ((this, format)) {
    (ShareCardTextSize.small, ShareCardFormat.square) => 32,
    (ShareCardTextSize.medium, ShareCardFormat.square) => 37,
    (ShareCardTextSize.large, ShareCardFormat.square) => 43,
    (ShareCardTextSize.small, ShareCardFormat.story) => 40,
    (ShareCardTextSize.medium, ShareCardFormat.story) => 46,
    (ShareCardTextSize.large, ShareCardFormat.story) => 54,
  };
}

class ShareCardTemplate {
  const ShareCardTemplate({
    required this.id,
    required this.name,
    required this.recommendedTextColor,
    required this.formats,
    required this.enabled,
    this.uploaded = const {},
  });

  final String id;
  final String name;
  final ShareCardTextColorMode recommendedTextColor;
  final List<ShareCardFormat> formats;
  final bool enabled;

  /// Artwork staff uploaded, by format; it wins over the app's own.
  final Map<ShareCardFormat, String> uploaded;

  bool supports(ShareCardFormat format) => enabled && formats.contains(format);

  bool get isPhoto => id == photoTemplateId;

  /// Ships with the app, so the app names it in the reader's language.
  bool get isBuiltIn => bundledShareArtwork.containsKey(id);

  /// The app's own artwork for a format — never a square asset stretched
  /// into a story canvas.
  String? assetFor(ShareCardFormat format) {
    if (!supports(format) ||
        !(bundledShareArtwork[id]?.contains(format) ?? false)) {
      return null;
    }
    return '$_assetRoot/daily_inspiration_share_card_${id}_${format.id}.webp';
  }

  /// The background for a format: uploaded artwork, else the app's own.
  ImageProvider? backgroundFor(ShareCardFormat format) {
    if (!supports(format)) return null;
    final url = uploaded[format];
    if (url != null) return NetworkImage(url);
    final asset = assetFor(format);
    return asset == null ? null : AssetImage(asset);
  }

  factory ShareCardTemplate.fromJson(Map<String, dynamic> json) =>
      ShareCardTemplate(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        recommendedTextColor:
            (json['recommended_text_color'] as String?) == 'dark'
            ? ShareCardTextColorMode.dark
            : ShareCardTextColorMode.light,
        formats: [
          for (final f in (json['formats'] as List? ?? []))
            if (f == 'story')
              ShareCardFormat.story
            else if (f == 'square')
              ShareCardFormat.square,
        ],
        enabled: json['enabled'] as bool? ?? true,
        uploaded: {
          for (final (format, key) in const [
            (ShareCardFormat.square, 'square_image_url'),
            (ShareCardFormat.story, 'story_image_url'),
          ])
            if ((json[key] as String? ?? '').trim().isNotEmpty)
              format: (json[key] as String).trim(),
        },
      );
}

class ShareCardData {
  const ShareCardData({
    required this.inspirationId,
    required this.slug,
    required this.shareExcerpt,
    required this.canonicalUrl,
    required this.sharingAllowed,
    required this.defaultTemplateId,
    required this.templates,
    required this.websiteLabel,
    this.author,
    this.source,
    this.photoUrl,
  });

  final String inspirationId;
  final String slug;
  final String shareExcerpt;
  final String canonicalUrl;
  final bool sharingAllowed;
  final String defaultTemplateId;
  final List<ShareCardTemplate> templates;
  final String websiteLabel;
  final String? author;
  final String? source;

  /// The inspiration's photo, for the photo design; null when it has none.
  final String? photoUrl;

  bool get hasSource =>
      (author?.trim().isNotEmpty ?? false) ||
      (source?.trim().isNotEmpty ?? false);

  String get sourceLabel => (author?.trim().isNotEmpty ?? false)
      ? author!.trim()
      : (source?.trim() ?? '');

  ShareCardTemplate templateById(String id) => templates.firstWhere(
    (t) => t.id == id,
    orElse: () => templates.isEmpty
        ? const ShareCardTemplate(
            id: 'cosmic',
            name: 'Cosmic',
            recommendedTextColor: ShareCardTextColorMode.light,
            formats: [ShareCardFormat.square, ShareCardFormat.story],
            enabled: true,
          )
        : templates.first,
  );

  factory ShareCardData.fromJson(Map<String, dynamic> json) {
    final photo = (json['photo_url'] as String? ?? '').trim();
    return ShareCardData(
      inspirationId: '${json['id'] ?? ''}',
      slug: json['slug'] as String? ?? '',
      shareExcerpt: json['share_excerpt'] as String? ?? '',
      canonicalUrl: json['canonical_url'] as String? ?? '',
      sharingAllowed: json['sharing_allowed'] as bool? ?? true,
      defaultTemplateId: json['default_template_id'] as String? ?? 'cosmic',
      templates: [
        for (final row in (json['templates'] as List? ?? []))
          ?_withArtwork(
            ShareCardTemplate.fromJson(row as Map<String, dynamic>),
            hasPhoto: photo.isNotEmpty,
          ),
      ],
      websiteLabel: json['website_label'] as String? ?? '',
      author: json['author'] as String?,
      source: json['category'] as String?,
      photoUrl: photo.isEmpty ? null : photo,
    );
  }
}

/// The composer's current settings. Immutable; every control returns a copy.
class ShareCardConfiguration {
  const ShareCardConfiguration({
    required this.format,
    required this.templateId,
    required this.alignment,
    required this.textColor,
    required this.textSize,
    required this.showLogo,
    required this.showSource,
    required this.showWebsite,
  });

  final ShareCardFormat format;
  final String templateId;
  final ShareCardTextAlignment alignment;
  final ShareCardTextColorMode textColor;
  final ShareCardTextSize textSize;
  final bool showLogo;
  final bool showSource;
  final bool showWebsite;

  static ShareCardConfiguration defaults(ShareCardData data) {
    final template = data.templateById(data.defaultTemplateId);
    return ShareCardConfiguration(
      format: ShareCardFormat.square,
      templateId: template.id,
      alignment: ShareCardTextAlignment.center,
      textColor: template.recommendedTextColor,
      textSize: ShareCardTextSize.medium,
      showLogo: true,
      showSource: data.hasSource,
      showWebsite: data.websiteLabel.isNotEmpty,
    );
  }

  ShareCardConfiguration copyWith({
    ShareCardFormat? format,
    String? templateId,
    ShareCardTextAlignment? alignment,
    ShareCardTextColorMode? textColor,
    ShareCardTextSize? textSize,
    bool? showLogo,
    bool? showSource,
    bool? showWebsite,
  }) => ShareCardConfiguration(
    format: format ?? this.format,
    templateId: templateId ?? this.templateId,
    alignment: alignment ?? this.alignment,
    textColor: textColor ?? this.textColor,
    textSize: textSize ?? this.textSize,
    showLogo: showLogo ?? this.showLogo,
    showSource: showSource ?? this.showSource,
    showWebsite: showWebsite ?? this.showWebsite,
  );

  bool matchesDefaults(ShareCardData data) {
    final d = defaults(data);
    return format == d.format &&
        templateId == d.templateId &&
        alignment == d.alignment &&
        textColor == d.textColor &&
        textSize == d.textSize &&
        showLogo == d.showLogo &&
        showSource == d.showSource &&
        showWebsite == d.showWebsite;
  }
}

class ShareCardRepository {
  ShareCardRepository(this._dio);

  final Dio _dio;

  Future<ShareCardData> load(String identifier) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        'inspirations/$identifier/share-data',
      );
      return ShareCardData.fromJson(res.data!);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status == 404 || status == 410) throw const InspirationNotFound();
      rethrow;
    }
  }
}

final shareCardRepositoryProvider = Provider<ShareCardRepository>(
  (ref) => ShareCardRepository(ref.watch(dioProvider)),
);

final shareCardDataProvider = FutureProvider.family
    .autoDispose<ShareCardData, String>((ref, id) {
      return ref.watch(shareCardRepositoryProvider).load(id);
    });

/// [template] with only the formats it has artwork for (uploaded or in this
/// release); null when it has none. The photo design is drawn from the photo, so it stays
/// whenever there is one.
ShareCardTemplate? _withArtwork(
  ShareCardTemplate template, {
  required bool hasPhoto,
}) {
  if (template.isPhoto) return hasPhoto ? template : null;
  final bundled = bundledShareArtwork[template.id] ?? const {};
  final formats = [
    for (final f in template.formats)
      if (bundled.contains(f) || template.uploaded.containsKey(f)) f,
  ];
  if (formats.isEmpty) return null;
  return ShareCardTemplate(
    id: template.id,
    name: template.name,
    recommendedTextColor: template.recommendedTextColor,
    formats: formats,
    enabled: template.enabled,
    uploaded: template.uploaded,
  );
}
