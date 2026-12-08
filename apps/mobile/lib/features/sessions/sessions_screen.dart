import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../events/event_reminders.dart' show eventClockProvider;
import 'session_models.dart';
import 'session_widgets.dart';

/// Online sessions (design 10.1): upcoming or past, filtered by kind. Each
/// card says up front where the session happens and the reader's RSVP.
class SessionsScreen extends ConsumerStatefulWidget {
  const SessionsScreen({super.key});

  @override
  ConsumerState<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends ConsumerState<SessionsScreen> {
  bool _past = false;
  SessionType? _type;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(sessionListProvider(_past));
    final now = ref.watch(eventClockProvider)();
    final loggedIn = ref.watch(isLoggedInProvider);
    final all = async.asData?.value;
    final shown = all == null
        ? null
        : [
            for (final s in all)
              if (_type == null || s.type == _type) s,
          ];
    // The hero: the next Q&A taking questions now (upcoming only).
    final hero = _past || shown == null
        ? null
        : shown.where((s) => s.questionsOpen && !s.cancelled).firstOrNull;

    final filters = [
      (null, t.qaFilterAll),
      (SessionType.qa, t.qaFilterQa),
      (SessionType.meeting, t.qaFilterMeetings),
      (SessionType.studyCircle, t.qaFilterStudyCircles),
    ];

    return SessionScaffold(
      title: t.qaSessionsTitle,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(sessionListProvider(_past)),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          children: [
            JcfSegmented<bool>(
              segments: [(false, t.qaUpcoming), (true, t.qaPast)],
              selected: _past,
              onChanged: (v) => setState(() => _past = v),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (type, label) in filters)
                  JcfChip(
                    label: label,
                    selected: _type == type,
                    onTap: () => setState(() => _type = type),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (shown == null)
              async.hasError
                  ? SessionMessage(
                      icon: Icons.wifi_off_rounded,
                      title: t.qaLoadError,
                      actionLabel: t.learnRetryLoad,
                      onAction: () =>
                          ref.invalidate(sessionListProvider(_past)),
                    )
                  : const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    )
            else if (shown.isEmpty)
              SessionMessage(
                icon: Icons.event_busy_rounded,
                title: _past ? t.qaNoPast : t.qaNoUpcoming,
              )
            else ...[
              if (hero != null) ...[
                _SessionHero(session: hero, now: now),
                const SizedBox(height: 10),
              ],
              for (final s in shown)
                if (s != hero) ...[
                  SessionRow(session: s),
                  const SizedBox(height: 10),
                ],
            ],
            if (loggedIn) ...[
              const SizedBox(height: 8),
              JcfCard(
                flat: true,
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    JcfListRow(
                      leading: const JcfIconTile(
                        icon: Icons.forum_rounded,
                        size: 40,
                      ),
                      title: t.qaMyQuestionsTitle,
                      showChevron: true,
                      onTap: () => context.push('/sessions/questions/mine'),
                    ),
                    const Divider(height: 1, color: JcfColors.line),
                    JcfListRow(
                      leading: const JcfIconTile(
                        icon: Icons.thumb_up_alt_rounded,
                        size: 40,
                        tone: JcfTone.purple,
                      ),
                      title: t.qaUpvotedTitle,
                      showChevron: true,
                      onTap: () => context.push('/sessions/questions/upvoted'),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "Questions open now": the Q&A taking questions, with Ask and the
/// reader's RSVP.
class _SessionHero extends StatelessWidget {
  const _SessionHero({required this.session, required this.now});

  final OnlineSession session;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final s = session;
    return Semantics(
      container: true,
      child: Material(
        color: JcfColors.cosmic800,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/sessions/${s.id}'),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [JcfColors.cosmic900, JcfColors.cosmic600],
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.qaQuestionsOpenNow.toUpperCase(),
                  style: JcfText.eyebrow.copyWith(color: JcfColors.sky300),
                ),
                const SizedBox(height: 6),
                Text(
                  s.title,
                  style: JcfText.h3.copyWith(color: Colors.white, fontSize: 20),
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    sessionDayTime(locale, s.startsAt),
                    s.inApp ? t.qaInTheApp : s.platform.label,
                    t.qaQuestionsSoFar(s.questionCount),
                  ].where((p) => p.isNotEmpty).join(' · '),
                  style: JcfText.small.copyWith(color: const Color(0xFFDCE6FF)),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    JcfButton(
                      label: t.qaAskAQuestion,
                      variant: JcfButtonVariant.white,
                      size: JcfButtonSize.small,
                      expand: false,
                      onPressed: () => context.push('/sessions/${s.id}/ask'),
                    ),
                    if (s.rsvp case final rsvp?)
                      JcfBadge(label: rsvpLabel(t, rsvp), tone: JcfTone.green),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One session in the list: date tile, title, when and how long, and
/// badges for where it happens, who it is for and the reader's RSVP.
class SessionRow extends StatelessWidget {
  const SessionRow({super.key, required this.session});

  final OnlineSession session;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final s = session;
    final (audience, audienceTone) = audienceBadge(t, s.audience);
    return JcfCard(
      padding: const EdgeInsets.all(12),
      onTap: () => context.push('/sessions/${s.id}'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SessionDateTile(when: s.startsAt),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.title, style: JcfText.title.copyWith(fontSize: 15)),
                const SizedBox(height: 2),
                Text(
                  '${sessionDayTime(locale, s.startsAt)} · '
                  '${sessionLength(t, s.durationMinutes)}',
                  style: JcfText.meta,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    JcfBadge(
                      label: sessionTypeLabel(t, s.type),
                      tone: sessionTypeTone(s.type),
                    ),
                    if (s.platform.label.isNotEmpty)
                      JcfBadge(
                        label: s.platform.label,
                        tone: s.inApp ? JcfTone.purple : JcfTone.dark,
                      ),
                    JcfBadge(label: audience, tone: audienceTone),
                    if (s.cancelled)
                      JcfBadge(label: t.qaCancelled, tone: JcfTone.rose)
                    else if (s.rsvp case final rsvp?)
                      JcfBadge(
                        label: rsvpLabel(t, rsvp),
                        tone: rsvp == RsvpStatus.notGoing
                            ? JcfTone.dark
                            : JcfTone.green,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
