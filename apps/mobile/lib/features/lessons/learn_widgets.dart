import 'package:flutter/material.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';

/// Pieces shared by the Learn screens (designs 5.1–5.5, 5.13, 5.27),
/// built on the Design Foundations components.

const teachingFallbackAsset = 'assets/images/guest_public_teaching.webp';

/// "Video", "Audio" or "Written".
String teachingKindLabel(AppLocalizations t, String kind) => switch (kind) {
  'audio' => t.learnTypeAudio,
  'written' => t.learnTypeWritten,
  _ => t.learnTypeVideo,
};

/// The tinted tile for a format: blue play, green headphones, purple page.
(IconData, JcfTone) teachingKindLook(String kind) => switch (kind) {
  'audio' => (Icons.headphones_rounded, JcfTone.green),
  'written' => (Icons.article_outlined, JcfTone.purple),
  'reflection' => (Icons.self_improvement_rounded, JcfTone.blue),
  'practice' => (Icons.spa_rounded, JcfTone.green),
  _ => (Icons.play_arrow_rounded, JcfTone.blue),
};

/// A teaching language's name in the reader's language. The server's
/// label is the fallback for a language this build does not know.
String contentLanguageName(
  AppLocalizations t,
  String code, [
  String fallback = '',
]) => switch (code) {
  // JIVA uses ISO 639-1 codes; the old API used names.
  'en' || 'english' => t.languageEnglish,
  'tw' || 'twi' => t.learnLanguageTwi,
  'fr' => t.languageFrench,
  'es' => t.languageSpanish,
  'de' => t.languageGerman,
  'pt' => t.languagePortuguese,
  'ar' => t.languageArabic,
  'sw' => t.languageSwahili,
  _ => fallback.isNotEmpty && fallback != code ? fallback : code,
};

/// Two letters for the language chip ("EN").
String contentLanguageCode(String code) => switch (code) {
  'english' => 'EN',
  'twi' => 'TW',
  _ => code.length >= 2 ? code.substring(0, 2).toUpperCase() : code,
};

/// Whole minutes, rounded up, so a short piece never reads "0 min".
int? minutesOf(int? seconds) =>
    seconds == null || seconds <= 0 ? null : (seconds / 60).ceil();

/// "24:36" or "1:02:05".
String formatClock(int seconds) {
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = (seconds % 60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
}

/// The thumbnail badge: a clock for media, minutes for a written piece.
String durationBadge(AppLocalizations t, Teaching teaching) {
  final seconds = teaching.durationSeconds;
  if (seconds == null || seconds <= 0) return '';
  if (teaching.effectiveKind == 'written') {
    return t.minutesShort(minutesOf(seconds)!);
  }
  return formatClock(seconds);
}

/// "Video · 24 min · English · Dr. Baffour Jan", skipping what is
/// missing. Each part is already localised; the separator is the
/// design's, used across the app.
String teachingMeta(
  AppLocalizations t,
  Teaching teaching, {
  bool duration = false,
  bool language = true,
  bool author = true,
}) {
  final minutes = minutesOf(teaching.durationSeconds);
  final kind = teaching.effectiveKind;
  return [
    teachingKindLabel(t, kind),
    if (duration && minutes != null)
      kind == 'written' ? t.learnMinRead(minutes) : t.minutesShort(minutes),
    if (language && teaching.language.isNotEmpty)
      contentLanguageName(t, teaching.language),
    if (author && teaching.author.isNotEmpty) teaching.author,
  ].join(' · ');
}

/// A thumbnail with its duration badge in the end corner.
class TeachingThumb extends StatelessWidget {
  const TeachingThumb({
    super.key,
    required this.teaching,
    required this.width,
    required this.height,
    this.dimmed = false,
    this.progress,
  });

  final Teaching teaching;
  final double width;
  final double height;

  /// A locked teaching's artwork is faded.
  final bool dimmed;

  /// 0–1: a thin progress bar along the bottom (continue card).
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final badge = durationBadge(t, teaching);
    return ClipRRect(
      borderRadius: BorderRadius.circular(JcfRadii.sm),
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Opacity(
              opacity: dimmed ? 0.7 : 1,
              child: RemoteImage(
                url: teaching.thumbnailUrl,
                asset: teachingFallbackAsset,
                width: width,
                height: height,
              ),
            ),
            if (badge.isNotEmpty)
              PositionedDirectional(
                end: 5,
                bottom: progress == null ? 5 : 9,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: JcfTone.dark.surface,
                    borderRadius: BorderRadius.circular(JcfRadii.pill),
                  ),
                  child: Text(
                    badge,
                    // A fixed-size badge on a fixed-size image.
                    textScaler: TextScaler.noScaling,
                    style: JcfText.meta.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: JcfColors.white,
                    ),
                  ),
                ),
              ),
            if (progress != null)
              PositionedDirectional(
                start: 0,
                end: 0,
                bottom: 0,
                child: Container(
                  height: 4,
                  color: Colors.white.withValues(alpha: 0.4),
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: progress!.clamp(0.0, 1.0),
                    child: Container(color: JcfColors.blue600),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// "🔒 Students · InnerSpace path" under a teaching the reader cannot
/// open yet (design 5.2).
class LockLine extends StatelessWidget {
  const LockLine({super.key, required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Row(
      children: [
        const Icon(Icons.lock_rounded, size: 13, color: JcfColors.blue800),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            t.learnLockedPath(path),
            style: JcfText.meta.copyWith(
              fontWeight: FontWeight.w700,
              color: JcfColors.blue800,
            ),
          ),
        ),
      ],
    );
  }
}

/// The library row (design 5.2): thumbnail with duration, title, meta,
/// and the lock line when the reader cannot open it.
class TeachingRow extends StatelessWidget {
  const TeachingRow({super.key, required this.teaching, required this.onTap});

  final Teaching teaching;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final meta = teachingMeta(t, teaching);
    final locked = teaching.isLocked;
    final path = teaching.pathName;
    return Semantics(
      button: true,
      label: [
        teaching.topic,
        meta,
        if (durationBadge(t, teaching).isNotEmpty &&
            minutesOf(teaching.durationSeconds) != null)
          t.minutesShort(minutesOf(teaching.durationSeconds)!),
        if (locked) '${t.learnStatusLocked}, ${t.learnLockedPath(path)}',
      ].join('. '),
      excludeSemantics: true,
      child: JcfCard(
        padding: const EdgeInsets.all(10),
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TeachingThumb(
              teaching: teaching,
              width: 104,
              height: 66,
              dimmed: locked,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    teaching.topic,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: JcfText.title,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    meta,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: JcfText.meta,
                  ),
                  if (locked && path.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    LockLine(path: path),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// [text] with every case-insensitive occurrence of [query] in bold on a
/// soft highlight (design 5.3).
class HighlightedText extends StatelessWidget {
  const HighlightedText({
    super.key,
    required this.text,
    required this.query,
    required this.style,
    this.maxLines,
  });

  final String text;
  final String query;
  final TextStyle style;
  final int? maxLines;

  static const highlight = Color(0xFFFFF1C2);

  /// The pieces of [text], each flagged as matching [query] or not.
  static List<(String, bool)> split(String text, String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return [(text, false)];
    final haystack = text.toLowerCase();
    final parts = <(String, bool)>[];
    var start = 0;
    while (true) {
      final index = haystack.indexOf(needle, start);
      if (index < 0) break;
      if (index > start) parts.add((text.substring(start, index), false));
      parts.add((text.substring(index, index + needle.length), true));
      start = index + needle.length;
    }
    if (start < text.length) parts.add((text.substring(start), false));
    return parts;
  }

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        for (final (part, match) in split(text, query))
          TextSpan(
            text: part,
            style: match
                ? const TextStyle(
                    fontWeight: FontWeight.w800,
                    backgroundColor: highlight,
                  )
                : null,
          ),
      ],
    ),
    style: style,
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
  );
}

/// A translated sentence with some of its placeholders in bold, without
/// splitting the sentence into fragments a translator cannot reorder.
///
/// [build] is called with marker strings; the result is split on them and
/// each marker is replaced by its value in [bold].
List<InlineSpan> boldPlaceholders(
  String Function(List<String> markers) build,
  List<String> values, {
  TextStyle bold = const TextStyle(
    fontWeight: FontWeight.w700,
    color: JcfColors.ink900,
  ),
}) {
  final markers = [for (var i = 0; i < values.length; i++) '\u0001$i\u0002'];
  final text = build(markers);
  final spans = <InlineSpan>[];
  var rest = text;
  while (rest.isNotEmpty) {
    var nearest = -1;
    var which = -1;
    for (var i = 0; i < markers.length; i++) {
      final at = rest.indexOf(markers[i]);
      if (at >= 0 && (nearest < 0 || at < nearest)) {
        nearest = at;
        which = i;
      }
    }
    if (nearest < 0) {
      spans.add(TextSpan(text: rest));
      break;
    }
    if (nearest > 0) spans.add(TextSpan(text: rest.substring(0, nearest)));
    spans.add(TextSpan(text: values[which], style: bold));
    rest = rest.substring(nearest + markers[which].length);
  }
  return spans;
}

/// A white app bar row: back, an h2 title and optional trailing actions
/// (canvas `.appbar`).
class LearnAppBar extends StatelessWidget {
  const LearnAppBar({
    super.key,
    required this.title,
    required this.onBack,
    this.actions = const [],
  });

  final String title;
  final VoidCallback onBack;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
      child: Row(
        children: [
          JcfIconButton(
            icon: Icons.arrow_back_rounded,
            tooltip: t.back,
            onPressed: onBack,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: JcfText.appBar,
              ),
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}
