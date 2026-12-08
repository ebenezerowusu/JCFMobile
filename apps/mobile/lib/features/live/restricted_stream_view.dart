import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart' show RemoteImage;
import '../../l10n/app_localizations.dart';
import 'live_catalog.dart';
import 'live_models.dart';
import 'live_widgets.dart';

/// A stream (or its replay) the reader may not open (design 9.13): it says
/// who it is for instead of showing a broken player, points to a stream
/// that is open to them right now, and offers the way in — sign in for a
/// guest, the student path for a member, as Learn's locked teachings do
/// (5.13). The server decides access; this only explains it.
class RestrictedStreamView extends ConsumerWidget {
  const RestrictedStreamView({
    super.key,
    required this.event,
    required this.onBack,
  });

  final LiveEventDetail event;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final access = event.access;
    final width = MediaQuery.sizeOf(context).width;
    final students = access.requiredTier == 'students';
    final headline = students
        ? t.studentsOnlyEvent
        : access.requiredTier == 'members'
        ? t.membersOnlyEvent
        : t.signInToWatch;
    final body = students
        ? t.liveRestrictedStudentsBody
        : t.liveRestrictedMembersBody;

    // Something live that this reader can open, if there is one.
    final hub = ref.watch(liveHubProvider).asData?.value;
    LiveStreamCard? openNow;
    for (final card in hub?.liveNow ?? const <LiveStreamCard>[]) {
      if (card.id != event.id && card.access.allowed) {
        openNow = card;
        break;
      }
    }

    return Scaffold(
      backgroundColor: JcfColors.white,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: JcfColors.cosmic900,
            child: Padding(
              padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    RemoteImage(
                      url: event.posterUrl,
                      asset: '$liveAssets/live_now_player_stream_poster.webp',
                      width: width,
                      height: width * 9 / 16,
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(color: Color(0x99060E4A)),
                    ),
                    const Center(
                      child: JcfIconTile(
                        icon: Icons.lock_rounded,
                        tone: JcfTone.dark,
                        size: 64,
                        rounded: true,
                      ),
                    ),
                    PositionedDirectional(
                      top: 4,
                      start: 6,
                      child: JcfIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: t.back,
                        onDark: true,
                        onPressed: onBack,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              key: const ValueKey('live-restricted'),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: LiveAccessBadge(tier: access.requiredTier),
                ),
                const SizedBox(height: 10),
                Semantics(
                  header: true,
                  child: Text(event.title, style: JcfText.h2),
                ),
                const SizedBox(height: 8),
                Text(
                  headline,
                  style: JcfText.title.copyWith(color: JcfColors.ink900),
                ),
                const SizedBox(height: 6),
                Text(
                  body,
                  style: JcfText.body.copyWith(color: JcfColors.ink700),
                ),
                if (access.signInRequired) ...[
                  const SizedBox(height: 10),
                  JcfNote(
                    icon: Icons.person_outline_rounded,
                    child: Text(t.liveRestrictedSignInNote),
                  ),
                ],
                if (openNow != null) ...[
                  const SizedBox(height: 16),
                  JcfCard(
                    key: const ValueKey('live-restricted-open-now'),
                    flat: true,
                    color: JcfColors.sky50,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.liveRestrictedOpenNow, style: JcfText.h3),
                        const SizedBox(height: 4),
                        Text(
                          t.liveRestrictedOpenNowBody(openNow.title),
                          style: JcfText.small,
                        ),
                        const SizedBox(height: 4),
                        TextButton(
                          onPressed: () =>
                              context.pushReplacement('/live/${openNow!.id}'),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(0, JcfSpacing.minTap),
                            foregroundColor: JcfColors.blue700,
                          ),
                          child: Text(
                            t.liveRestrictedWatch(openNow.title),
                            style: JcfText.small.copyWith(
                              color: JcfColors.blue700,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (access.signInRequired)
                    JcfButton(
                      key: const ValueKey('live-restricted-sign-in'),
                      label: t.signIn,
                      onPressed: () => context.push('/login'),
                    )
                  else if (students)
                    JcfButton(
                      key: const ValueKey('live-restricted-path'),
                      label: t.liveRestrictedAboutPath,
                      onPressed: () => context.push('/path'),
                    ),
                  const SizedBox(height: 4),
                  JcfButton(
                    key: const ValueKey('live-restricted-back'),
                    label: t.liveBackToLive,
                    variant: JcfButtonVariant.ghost,
                    onPressed: () => context.go('/live'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
