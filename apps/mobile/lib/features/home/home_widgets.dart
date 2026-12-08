import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/brand.dart';
import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../activities/home_feed.dart';
import '../inspiration/inspiration_repository.dart';

/// Pieces shared by the three home screens (design 4.1–4.3), built on the
/// Design Foundations components.

/// The canvas `.cosmic` fill: the brand's deep-sky radial gradient, used
/// behind the student hero.
const cosmicGradient = RadialGradient(
  center: AlignmentDirectional(0.7, -0.8),
  radius: 1.3,
  colors: [
    Color(0xFF2A54E6), // canvas .cosmic first stop; no token of its own
    JcfColors.cosmic600,
    JcfColors.cosmic800,
    JcfColors.cosmic900,
  ],
  stops: [0, 0.38, 0.7, 1],
);

/// The side margin of a home screen: the canvas gutter on a phone, and a
/// centred 560-wide column on a tablet.
double homeGutter(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  return width >= 600 ? (width - 560) / 2 : JcfSpacing.gutter;
}

/// How much the reader has scaled text, as a factor (1.0 = default).
double textScaleOf(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) / 10;

/// Text with an action at its end — or, when the space is too narrow for
/// the reader's text size, the action moved underneath, so neither is ever
/// squeezed into overflow.
class TextWithAction extends StatelessWidget {
  const TextWithAction({
    super.key,
    required this.text,
    required this.action,
    this.leading,
    this.breakpoint = 300,
  });

  final Widget text;
  final Widget action;
  final Widget? leading;

  /// The width, at default text size, below which the action wraps.
  final double breakpoint;

  @override
  Widget build(BuildContext context) {
    final scale = textScaleOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = constraints.maxWidth < breakpoint * scale;
        final head = Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 12)],
            Expanded(child: text),
            if (!stacked) ...[const SizedBox(width: 12), action],
          ],
        );
        if (!stacked) return head;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            head,
            const SizedBox(height: 10),
            Align(alignment: AlignmentDirectional.centerStart, child: action),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Header
// ---------------------------------------------------------------------------

/// The home header (designs 4.1–4.3): the logo, then either the two-line
/// wordmark (guest) or a tier badge (member, student), then search and the
/// bell with its unread count.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.onSearch,
    required this.onBell,
    this.badge,
    this.showWordmark = false,
    this.unreadCount = 0,
    this.bellLabel,
  });

  final VoidCallback onSearch;
  final VoidCallback onBell;

  /// A [TierBadge] beside the actions.
  final Widget? badge;
  final bool showWordmark;
  final int unreadCount;

  /// Overrides the bell's spoken label (the guest's says to sign in).
  final String? bellLabel;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Row(
      children: [
        Semantics(
          label: t.splashLogoLabel,
          image: true,
          child: const ExcludeSemantics(child: JcfLogo(size: 46)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: showWordmark
              ? const _Wordmark()
              : Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: badge ?? const SizedBox.shrink(),
                ),
        ),
        const SizedBox(width: 4),
        JcfIconButton(
          icon: Icons.search_rounded,
          tooltip: t.searchTitle,
          onPressed: onSearch,
        ),
        _BellButton(
          count: unreadCount,
          label: bellLabel ?? t.notificationsUnread(unreadCount),
          onPressed: onBell,
        ),
      ],
    );
  }
}

/// "JAN COSMIC / FOUNDATION" — the brand name, set in two lines and shrunk
/// rather than clipped when the reader's text is large.
class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    final style = JcfText.title.copyWith(
      fontSize: 16,
      height: 1.1,
      letterSpacing: 0.96, // .06em
      fontWeight: FontWeight.w800,
    );
    // The logo beside it carries the spoken name.
    return ExcludeSemantics(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('JAN COSMIC', style: style),
            Text('FOUNDATION', style: style),
          ],
        ),
      ),
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({
    required this.count,
    required this.label,
    required this.onPressed,
  });

  final int count;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        JcfIconButton(
          icon: Icons.notifications_none_rounded,
          tooltip: label,
          onPressed: onPressed,
        ),
        if (count > 0)
          PositionedDirectional(
            top: 4,
            end: 4,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: JcfColors.live,
                    borderRadius: BorderRadius.circular(JcfRadii.pill),
                    border: Border.all(color: JcfColors.white, width: 2),
                  ),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    textScaler: TextScaler.noScaling,
                    style: JcfText.meta.copyWith(
                      fontSize: 10,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      color: JcfColors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The header's tier pill: purple "Member" or blue "Student" with a cap.
class TierBadge extends StatelessWidget {
  const TierBadge({
    super.key,
    required this.label,
    required this.tone,
    this.icon,
  });

  final String label;
  final JcfTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 32),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    decoration: BoxDecoration(
      color: tone.surface,
      borderRadius: BorderRadius.circular(JcfRadii.pill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 16, color: tone.ink),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: JcfText.meta.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: tone.ink,
            ),
          ),
        ),
      ],
    ),
  );
}

/// A small pill with a leading icon, e.g. the orange streak badge.
class IconBadge extends StatelessWidget {
  const IconBadge({
    super.key,
    required this.label,
    required this.icon,
    required this.tone,
  });

  final String label;
  final IconData icon;
  final JcfTone tone;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 26),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(
      color: tone.surface,
      borderRadius: BorderRadius.circular(JcfRadii.pill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: tone.accent),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            style: JcfText.meta.copyWith(
              fontWeight: FontWeight.w700,
              color: tone.ink,
            ),
          ),
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// Section heading
// ---------------------------------------------------------------------------

/// The canvas `.sec-head`: an h2 heading and an optional "See All" link.
class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, this.onSeeAll});

  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Semantics(header: true, child: Text(title, style: JcfText.h2)),
        ),
        if (onSeeAll != null)
          Semantics(
            button: true,
            label: '${t.seeAll}, $title',
            excludeSemantics: true,
            child: InkWell(
              onTap: onSeeAll,
              borderRadius: BorderRadius.circular(JcfRadii.sm),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: JcfSpacing.minTap,
                  minWidth: JcfSpacing.minTap,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      t.seeAll,
                      style: JcfText.link.copyWith(fontSize: 14),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Guest home (4.1)
// ---------------------------------------------------------------------------

/// The guest's daily inspiration: one photo hero, navy fading in from the
/// start edge, the quote and a white "Read Reflection" button.
class GuestInspirationHero extends StatelessWidget {
  const GuestInspirationHero({super.key, this.inspiration});

  final Inspiration? inspiration;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final quote = inspiration == null
        ? t.defaultQuote
        : '“${inspiration!.quote}”';
    final open = inspiration == null
        ? null
        : () => context.push('/inspirations/${inspiration!.id}');
    return Semantics(
      container: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: ConstrainedBox(
          // 200 in the design; taller only when the reader's text is.
          constraints: const BoxConstraints(minHeight: 200),
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  'assets/images/guest_daily_inspiration_hero.webp',
                  fit: BoxFit.cover,
                  alignment: AlignmentDirectional.centerEnd,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => const DecoratedBox(
                    decoration: BoxDecoration(gradient: cosmicGradient),
                  ),
                ),
              ),
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.centerStart,
                      end: AlignmentDirectional.centerEnd,
                      colors: [
                        Color(0xD9060E4A), // cosmic900 at 85%
                        Color(0x59060E4A), // cosmic900 at 35%
                        Color(0x00060E4A),
                      ],
                      stops: [0, 0.7, 1],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 240),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.dailyInspiration.toUpperCase(),
                            style: JcfText.eyebrow.copyWith(
                              color: JcfColors.sky200,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            quote,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: JcfText.h2.copyWith(
                              fontSize: 20,
                              color: JcfColors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    JcfButton(
                      label: t.readReflection,
                      onPressed: open,
                      variant: JcfButtonVariant.white,
                      size: JcfButtonSize.small,
                      trailingIcon: Icons.chevron_right_rounded,
                      expand: false,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The largest title size (at most 13) at which every one of [titles]
/// fits on one line in [innerWidth], so the three journey cards share one
/// size and no title wraps or clips mid-word.
double journeyTitleSize(List<String> titles, double innerWidth) {
  var size = 13.0;
  for (final title in titles) {
    final painter = TextPainter(
      text: TextSpan(
        text: title,
        style: const TextStyle(
          fontFamily: JcfTypography.bodyFamily,
          fontWeight: FontWeight.w800,
          fontSize: 100,
        ),
      ),
      maxLines: 1,
      textDirection: ui.TextDirection.ltr,
    )..layout();
    final fit = 100 * (innerWidth - 2) / painter.width;
    if (fit < size) size = fit;
  }
  return size;
}

/// One "Begin your journey" shortcut: a white card with an illustration
/// on top, a one-line title and a line of copy with a chevron. Sits in a
/// horizontal row where the next card peeks in.
class JourneyCard extends StatelessWidget {
  const JourneyCard({
    super.key,
    required this.image,
    required this.title,
    required this.titleSize,
    required this.sub,
    required this.onTap,
  });

  final String image;
  final String title;
  final double titleSize;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: title,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(
                image,
                height: 84,
                width: double.infinity,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) =>
                    Container(height: 84, color: JcfColors.sky100),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.visible,
                        softWrap: false,
                        style: TextStyle(
                          color: JcfColors.ink900,
                          fontFamily: JcfTypography.bodyFamily,
                          fontSize: titleSize,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                sub.replaceAll('\n', ' '),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: JcfColors.ink500,
                                  fontFamily: JcfTypography.bodyFamily,
                                  fontSize: 10.5,
                                  height: 1.3,
                                ),
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded,
                                size: 16, color: JcfColors.ink900),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The guest's live card: a white row with a 96×72 thumbnail, a status
/// badge, the title and when and where. Status is derived from the server's
/// times, never cached as "live".
class LiveUpcomingCard extends StatelessWidget {
  const LiveUpcomingCard({super.key, required this.item});

  final ActivityItem item;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final status = item.status(DateTime.now());
    final (statusLabel, tone) = switch (status) {
      'live' => (t.statusLive, JcfTone.live),
      'starting_soon' => (t.statusStartingSoon, JcfTone.rose),
      _ => (t.statusUpcoming, JcfTone.blue),
    };
    final day = DateFormat('EEE, d MMM', locale).format(item.startsAt);
    final when = item.allDay
        ? day
        : '$day · ${DateFormat.jm(locale).format(item.startsAt)}';
    final where = item.venue.isEmpty ? t.onlineLabel : item.venue;

    return Semantics(
      button: true,
      label: '$statusLabel. ${item.title}. $when. $where',
      excludeSemantics: true,
      child: JcfCard(
        padding: const EdgeInsets.all(12),
        onTap: () => context.push(homeItemRoute(item)),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                'assets/images/guest_live_upcoming.webp',
                width: 96,
                height: 72,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const SizedBox(
                  width: 96,
                  height: 72,
                  child: ColoredBox(color: JcfColors.sky100),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  JcfBadge(label: statusLabel, tone: tone, dot: true),
                  const SizedBox(height: 4),
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: JcfText.h3.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  Text('$when · $where', style: JcfText.meta),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A public teaching: 120×76 thumbnail with a duration badge when the
/// length is known, the title and "Video · author".
class TeachingCard extends StatelessWidget {
  const TeachingCard({super.key, required this.teaching});

  final Teaching teaching;

  String get _duration {
    final s = teaching.durationSeconds;
    if (s == null || s <= 0) return '';
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    final r = (s % 60).toString().padLeft(2, '0');
    return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$r' : '$m:$r';
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final kind = teaching.mediaKind == 'audio' ? t.kindAudio : t.kindVideo;
    final by = teaching.author.isNotEmpty ? teaching.author : teaching.format;
    final meta = by.isEmpty ? kind : '$kind · $by';
    const fallback = 'assets/images/guest_public_teaching.webp';

    return Semantics(
      button: true,
      label: [
        teaching.topic,
        meta,
        if (_duration.isNotEmpty) _duration,
      ].join('. '),
      excludeSemantics: true,
      child: JcfCard(
        padding: const EdgeInsets.all(12),
        onTap: () => context.push('/lessons/${teaching.slug}'),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: 120,
                height: 76,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    RemoteImage(
                      url: teaching.thumbnailUrl,
                      asset: fallback,
                      width: 120,
                      height: 76,
                    ),
                    if (_duration.isNotEmpty)
                      PositionedDirectional(
                        end: 6,
                        bottom: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: JcfTone.dark.surface,
                            borderRadius: BorderRadius.circular(JcfRadii.pill),
                          ),
                          child: Text(
                            _duration,
                            textScaler: TextScaler.noScaling,
                            style: JcfText.meta.copyWith(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: JcfColors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    teaching.topic,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: JcfText.h3.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(meta, style: JcfText.meta),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The guest's navy sign-in bar, floating above the tab bar (4.1).
class GuestSignInBar extends StatelessWidget {
  const GuestSignInBar({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    void signIn() => context.push('/login');
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x4D060E4A),
            blurRadius: 30,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Material(
        color: JcfColors.ink900,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: signIn,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 12, 12),
            child: TextWithAction(
              text: Semantics(
                container: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      t.alreadyPartOfJcf,
                      style: JcfText.body.copyWith(
                        fontSize: 14.5,
                        height: 1.3,
                        fontWeight: FontWeight.w700,
                        color: JcfColors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      t.signInBannerSub,
                      style: JcfText.small.copyWith(
                        fontSize: 12.5,
                        height: 1.35,
                        color: JcfColors.sky200,
                      ),
                    ),
                  ],
                ),
              ),
              action: JcfButton(
                label: t.signIn,
                onPressed: signIn,
                size: JcfButtonSize.small,
                expand: false,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The sign-in prompt a guest gets from the bell: notifications are
/// personal, so there is nothing to show until they sign in.
Future<void> showGuestSignInSheet(BuildContext context) {
  return showJcfSheet<void>(
    context: context,
    builder: (sheetContext) {
      final t = AppLocalizations.of(sheetContext)!;
      return SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(
              child: JcfIconTile(
                icon: Icons.notifications_none_rounded,
                size: 64,
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                t.guestNotificationsTitle,
                textAlign: TextAlign.center,
                style: JcfText.h2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              t.signInBannerSub,
              textAlign: TextAlign.center,
              style: JcfText.body,
            ),
            const SizedBox(height: 20),
            JcfButton(
              label: t.signIn,
              onPressed: () {
                Navigator.of(sheetContext).pop();
                context.push('/login');
              },
            ),
            const SizedBox(height: 8),
            JcfButton(
              label: t.notNow,
              variant: JcfButtonVariant.ghost,
              onPressed: () => Navigator.of(sheetContext).pop(),
            ),
          ],
        ),
      );
    },
  );
}

/// The sign-in call used inside other screens (Practice, More for a guest).
class SignInBanner extends StatelessWidget {
  const SignInBanner({
    super.key,
    required this.title,
    required this.sub,
    required this.cta,
  });

  final String title;
  final String sub;
  final String cta;

  @override
  Widget build(BuildContext context) {
    return JcfCard(
      color: JcfColors.sky100,
      flat: true,
      padding: const EdgeInsets.all(16),
      child: TextWithAction(
        breakpoint: 340,
        leading: const JcfIconTile(
          icon: Icons.groups_rounded,
          size: 44,
          tone: JcfTone.blue,
        ),
        text: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: JcfText.title.copyWith(fontSize: 14.5)),
            const SizedBox(height: 3),
            Text(sub, style: JcfText.meta.copyWith(color: JcfColors.ink500)),
          ],
        ),
        action: JcfButton(
          label: cta,
          onPressed: () => context.push('/login'),
          size: JcfButtonSize.small,
          expand: false,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Signed-in homes (4.2, 4.3)
// ---------------------------------------------------------------------------

/// The member home's light inspiration card (132 high): photo at the end,
/// white fading in from the start, a dark quote under the eyebrow.
class LightInspirationCard extends StatelessWidget {
  const LightInspirationCard({super.key, this.inspiration});

  final Inspiration? inspiration;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final quote = inspiration == null
        ? t.defaultQuote
        : '“${inspiration!.quote}”';
    return Semantics(
      button: inspiration != null,
      label: '${t.dailyInspiration}. $quote',
      excludeSemantics: true,
      child: JcfCard(
        padding: EdgeInsets.zero,
        onTap: inspiration == null
            ? null
            : () => context.push('/inspirations/${inspiration!.id}'),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 132),
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  'assets/images/member_home/member_home_welcome_hero.webp',
                  fit: BoxFit.cover,
                  alignment: AlignmentDirectional.centerEnd,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.centerStart,
                      end: AlignmentDirectional.centerEnd,
                      colors: [
                        JcfColors.white,
                        JcfColors.white,
                        Color(0x99FFFFFF),
                        Color(0x00FFFFFF),
                      ],
                      stops: [0, 0.38, 0.6, 0.85],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 240),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        t.dailyInspiration.toUpperCase(),
                        style: JcfText.eyebrow,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        quote,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: JcfText.h3.copyWith(fontSize: 18, height: 1.25),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A round tinted icon tile with its label underneath (member shortcuts,
/// More groups).
class ShortcutTile extends StatelessWidget {
  const ShortcutTile({
    super.key,
    required this.icon,
    required this.tone,
    required this.label,
    required this.onTap,
    this.size = 56,
  });

  final IconData icon;
  final JcfTone tone;
  final String label;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                JcfIconTile(icon: icon, tone: tone, size: size),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: JcfText.meta.copyWith(
                    fontSize: 12.5,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                    color: JcfColors.ink900,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lays [children] out in rows of [columns], each cell an equal share of
/// the width (the canvas's `grid-template-columns: repeat(n, 1fr)`).
class TileGrid extends StatelessWidget {
  const TileGrid({
    super.key,
    required this.columns,
    required this.children,
    this.spacing = 8,
    this.runSpacing = 0,
  });

  final int columns;
  final List<Widget> children;
  final double spacing;
  final double runSpacing;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      if (rows.isNotEmpty && runSpacing > 0) {
        rows.add(SizedBox(height: runSpacing));
      }
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var c = 0; c < columns; c++) ...[
              if (c > 0) SizedBox(width: spacing),
              Expanded(
                child: i + c < children.length
                    ? children[i + c]
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      );
    }
    return Column(mainAxisSize: MainAxisSize.min, children: rows);
  }
}

/// The member home's announcement: image on the start side, eyebrow,
/// title and a line of the body.
class AnnouncementCard extends StatelessWidget {
  const AnnouncementCard({super.key, required this.announcement});

  final Announcement announcement;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label:
          '${t.announcementEyebrow}. ${announcement.title}. '
          '${announcement.listSummary}',
      excludeSemantics: true,
      child: JcfCard(
        padding: EdgeInsets.zero,
        onTap: () => context.push('/announcements'),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 96),
          child: Stack(
            children: [
              // The image fills the card's height, whatever the text makes it.
              PositionedDirectional(
                start: 0,
                top: 0,
                bottom: 0,
                width: 112,
                child: RemoteImage(
                  url: announcement.imageUrl,
                  asset:
                      'assets/images/member_home/'
                      'member_home_community_announcement.webp',
                  width: 112,
                  height: 112,
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(126, 14, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.announcementEyebrow.toUpperCase(),
                      style: JcfText.eyebrow.copyWith(fontSize: 10.5),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      announcement.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: JcfText.h3.copyWith(fontSize: 15),
                    ),
                    if (announcement.listSummary.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        announcement.listSummary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: JcfText.meta,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
