import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../sessions/session_widgets.dart' show localeOf;
import 'testimony_models.dart';

/// Shared pieces of the testimony screens (design 17).

String themeLabel(AppLocalizations t, TestimonyTheme theme) => switch (theme) {
  TestimonyTheme.peace => t.tmThemePeace,
  TestimonyTheme.practice => t.tmThemePractice,
  TestimonyTheme.family => t.tmThemeFamily,
  TestimonyTheme.gratitude => t.tmThemeGratitude,
  TestimonyTheme.other => t.tmThemeOther,
};

/// The name shown, never the person's own when anonymous.
String authorLabel(AppLocalizations t, Testimony x) =>
    x.anonymous ? t.tmAMember : x.authorName!;

String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.isEmpty || parts.first.isEmpty) return '';
  final first = parts.first[0];
  final last = parts.length > 1 && parts.last.isNotEmpty ? parts.last[0] : '';
  return (first + last).toUpperCase();
}

/// "Ama O." from "Ama Owusu" — the short form (17.4), as the server makes it.
String shortName(String full) {
  final parts = full.trim().split(RegExp(r'\s+'));
  if (parts.isEmpty || parts.first.isEmpty) return '';
  if (parts.length == 1) return parts.first;
  return '${parts.first} ${parts.last[0].toUpperCase()}.';
}

(String, JcfTone) testimonyStatusBadge(AppLocalizations t, TestimonyStatus s) =>
    switch (s) {
      TestimonyStatus.submitted => (t.tmStatusWaiting, JcfTone.blue),
      TestimonyStatus.inReview => (t.tmStatusInReview, JcfTone.blue),
      TestimonyStatus.changesSuggested => (t.tmStatusAnswer, JcfTone.orange),
      TestimonyStatus.published => (t.tmStatusPublished, JcfTone.green),
      TestimonyStatus.declined => (t.tmStatusDeclined, JcfTone.dark),
      TestimonyStatus.withdrawn => (t.tmStatusWithdrawn, JcfTone.dark),
    };

/// An initials circle, or a quiet icon for "A member".
class TestimonyAvatar extends StatelessWidget {
  const TestimonyAvatar({super.key, required this.testimony, this.size = 36});

  final Testimony testimony;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initials = testimony.anonymous
        ? ''
        : initialsOf(testimony.authorName!);
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: size / 2,
        backgroundColor: testimony.anonymous
            ? JcfColors.sky100
            : JcfColors.sky200,
        child: initials.isEmpty
            ? Icon(
                Icons.person_outline_rounded,
                size: size * 0.55,
                color: JcfColors.ink500,
              )
            : Text(
                initials,
                style: JcfText.title.copyWith(
                  fontSize: size * 0.36,
                  color: JcfColors.blue700,
                ),
              ),
      ),
    );
  }
}

/// One testimony in the feed (17.1).
class TestimonyCard extends StatelessWidget {
  const TestimonyCard({super.key, required this.testimony});

  final Testimony testimony;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final x = testimony;
    final when = x.publishedAt == null
        ? ''
        : DateFormat.MMMd(locale).format(x.publishedAt!);
    return JcfCard(
      key: ValueKey('testimony-${x.id}'),
      padding: const EdgeInsets.all(16),
      onTap: () => context.push('/testimonies/${x.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(x.title, style: JcfText.title.copyWith(fontSize: 16)),
          const SizedBox(height: 6),
          Text(
            '“${x.body}”',
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: JcfText.body.copyWith(color: JcfColors.ink700),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              TestimonyAvatar(testimony: x, size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      authorLabel(t, x),
                      style: JcfText.title.copyWith(fontSize: 14),
                    ),
                    Text(
                      [x.centre, when].where((s) => s.isNotEmpty).join(' · '),
                      style: JcfText.meta,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              JcfBadge(label: themeLabel(t, x.theme), tone: JcfTone.purple),
            ],
          ),
        ],
      ),
    );
  }
}
