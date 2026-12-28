import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../events/event_services.dart';
import 'session_models.dart';
import 'session_widgets.dart';

/// The session's recording (design 10.13): each answered question is a
/// chapter, so the reader can jump straight to an answer. A JCF Live
/// session plays in the replay player (design 9.12) from the chapter; an
/// outside meeting's recording opens where it is hosted.
class RecordingScreen extends ConsumerWidget {
  const RecordingScreen({super.key, required this.sessionId, this.startAt});

  final String sessionId;

  /// The answer the reader came for (10.6 "Watch the answer").
  final Duration? startAt;

  Future<void> _play(
    BuildContext context,
    WidgetRef ref,
    SessionRecording r, [
    Duration? at,
  ]) async {
    final t = AppLocalizations.of(context)!;
    if (r.isReplay) {
      final seconds = (at ?? Duration.zero).inSeconds;
      context.push(
        '/live/replays/${r.eventId}/play${seconds > 0 ? '?t=$seconds' : ''}',
      );
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ref.read(eventLinkOpenerProvider).open(r.url);
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(t.qaRecordingOpenFailed)));
    } else if (at != null && at > Duration.zero) {
      // An outside player cannot be told where to start.
      messenger.showSnackBar(
        SnackBar(content: Text(t.qaSkipTo(clockStamp(at)))),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(sessionRecordingProvider(sessionId));
    final r = async.asData?.value;
    if (r == null) {
      return SessionScaffold(
        title: t.qaRecordingTitle,
        background: JcfColors.white,
        body: Center(
          child: async.hasError
              ? SessionMessage(
                  icon: Icons.videocam_off_rounded,
                  title: async.error is SessionNotFound
                      ? t.qaRecordingNotReady
                      : t.qaLoadError,
                  actionLabel: async.error is SessionNotFound
                      ? null
                      : t.learnRetryLoad,
                  onAction: () =>
                      ref.invalidate(sessionRecordingProvider(sessionId)),
                )
              : const CircularProgressIndicator(),
        ),
      );
    }
    final s = r.session;
    final locale = localeOf(context);
    final (audience, audienceTone) = audienceBadge(t, s.audience);
    final highlight = startAt;

    return SessionScaffold(
      title: t.qaRecordingTitle,
      background: JcfColors.white,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Semantics(
            button: true,
            label: highlight == null
                ? t.qaPlayRecording
                : t.qaPlayFrom(clockStamp(highlight)),
            excludeSemantics: true,
            child: Material(
              borderRadius: BorderRadius.circular(JcfRadii.lg),
              clipBehavior: Clip.antiAlias,
              color: JcfColors.cosmic900,
              child: InkWell(
                key: const ValueKey('recording-play'),
                onTap: () => _play(context, ref, r, highlight),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [JcfColors.cosmic900, JcfColors.cosmic600],
                          ),
                        ),
                        child: SizedBox.expand(),
                      ),
                      const Icon(
                        Icons.play_circle_fill_rounded,
                        size: 64,
                        color: Colors.white,
                      ),
                      if (r.duration != null)
                        PositionedDirectional(
                          end: 12,
                          bottom: 10,
                          child: Text(
                            clockStamp(r.duration!),
                            style: JcfText.meta.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              JcfBadge(label: t.qaRecordingBadge, tone: JcfTone.purple),
              JcfBadge(label: audience, tone: audienceTone),
            ],
          ),
          const SizedBox(height: 8),
          Semantics(
            header: true,
            child: Text(s.title, style: JcfText.h2.copyWith(fontSize: 20)),
          ),
          const SizedBox(height: 4),
          Text(
            '${DateFormat.MMMEd(locale).format(s.startsAt)} · '
            '${t.qaQuestionsAnswered(r.answeredCount)}',
            style: JcfText.meta,
          ),
          const SizedBox(height: 16),
          Text(
            t.qaChaptersHeading(r.chapters.length),
            style: JcfText.h3.copyWith(fontSize: 16),
          ),
          const SizedBox(height: 8),
          if (r.chapters.isEmpty)
            Text(t.qaNoChapters, style: JcfText.small)
          else
            for (final c in r.chapters)
              _ChapterRow(
                chapter: c,
                highlighted: highlight != null && c.at == highlight,
                onTap: () => _play(context, ref, r, c.at),
              ),
        ],
      ),
    );
  }
}

class _ChapterRow extends StatelessWidget {
  const _ChapterRow({
    required this.chapter,
    required this.highlighted,
    required this.onTap,
  });

  final RecordingChapter chapter;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final stamp = clockStamp(chapter.at);
    return Semantics(
      button: true,
      label: t.qaChapterLabel(stamp, chapter.text),
      excludeSemantics: true,
      child: Material(
        color: highlighted ? JcfColors.sky50 : Colors.transparent,
        borderRadius: BorderRadius.circular(JcfRadii.sm),
        child: InkWell(
          key: ValueKey('chapter-${chapter.questionId}'),
          borderRadius: BorderRadius.circular(JcfRadii.sm),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 56,
                    child: Text(
                      stamp,
                      style: JcfText.small.copyWith(
                        color: JcfColors.blue700,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          chapter.text,
                          style: JcfText.small.copyWith(
                            color: JcfColors.ink900,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (chapter.mine || chapter.upvoted) ...[
                          const SizedBox(height: 4),
                          JcfBadge(
                            label: chapter.mine
                                ? t.qaYourQuestionBadge
                                : t.qaYouUpvoted,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
