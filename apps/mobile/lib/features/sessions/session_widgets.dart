import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/relative_time.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import 'session_models.dart';

/// Shared pieces of the online Q&A & meetings screens (design 10).

String localeOf(BuildContext context) =>
    Localizations.localeOf(context).toString();

/// "Thu 10 Dec · 7:00 PM".
String sessionDayTime(String locale, DateTime when) =>
    '${DateFormat.MMMEd(locale).format(when)} · ${DateFormat.jm(locale).format(when)}';

/// "Thursday 10 December · 7:00 – 8:30 PM".
String sessionLongWhen(String locale, OnlineSession s) =>
    '${DateFormat.MMMMEEEEd(locale).format(s.startsAt)} · '
    '${DateFormat.jm(locale).format(s.startsAt)} – '
    '${DateFormat.jm(locale).format(s.endsAt)}';

/// "1 hr", "45 min", "1 hr 30 min".
String sessionLength(AppLocalizations t, int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h == 0) return t.qaMinutes(m);
  if (m == 0) return t.qaHours(h);
  return '${t.qaHours(h)} ${t.qaMinutes(m)}';
}

/// "42:10" or "1:29:40".
String clockStamp(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:$m:$s' : '$m:$s';
}

String sessionTypeLabel(AppLocalizations t, SessionType type) => switch (type) {
  SessionType.qa => t.qaTypeQa,
  SessionType.meeting => t.qaTypeMeeting,
  SessionType.studyCircle => t.qaTypeStudyCircle,
};

JcfTone sessionTypeTone(SessionType type) => switch (type) {
  SessionType.qa => JcfTone.purple,
  SessionType.meeting => JcfTone.dark,
  SessionType.studyCircle => JcfTone.teal,
};

(String, JcfTone) audienceBadge(AppLocalizations t, String audience) =>
    switch (audience) {
      'members' => (t.qaAudienceMembers, JcfTone.blue),
      'students' => (t.qaAudienceStudents, JcfTone.orange),
      _ => (t.qaAudienceEveryone, JcfTone.green),
    };

/// Where a session happens, said plainly: "JCF Live, inside the app" or
/// "On Zoom, outside the app".
String sessionWhereLine(AppLocalizations t, OnlineSession s) {
  if (s.inApp) return t.qaWhereInApp;
  final label = s.platform.label;
  return label.isEmpty ? t.qaWhereOutsideGeneric : t.qaWhereOutside(label);
}

String rsvpLabel(AppLocalizations t, RsvpStatus status) => switch (status) {
  RsvpStatus.going => t.qaRsvpGoingBadge,
  RsvpStatus.maybe => t.qaRsvpMaybeBadge,
  RsvpStatus.notGoing => t.qaRsvpNotGoingBadge,
};

/// The badge a question carries for its asker (10.8) or in a list.
(String, JcfTone) questionStatusBadge(AppLocalizations t, SessionQuestion q) =>
    switch (q.status) {
      QuestionStatus.pending => (t.qaStatusInReview, JcfTone.orange),
      QuestionStatus.approved =>
        q.answeringNow
            ? (t.qaAnsweringNow, JcfTone.live)
            : q.queuePosition == null
            ? (t.qaStatusInQueue, JcfTone.blue)
            : (t.qaStatusInQueuePosition(q.queuePosition!), JcfTone.blue),
      QuestionStatus.answered => (t.qaStatusAnswered, JcfTone.green),
      QuestionStatus.hidden => (
        hiddenReasonBadge(t, q.hiddenReason),
        JcfTone.dark,
      ),
    };

String hiddenReasonBadge(AppLocalizations t, String reason) => switch (reason) {
  'merged' => t.qaHiddenMerged,
  'not_reached' => t.qaHiddenNotReached,
  'off_topic' => t.qaHiddenOffTopic,
  _ => t.qaHiddenOther,
};

String hiddenReasonText(AppLocalizations t, SessionQuestion q) =>
    switch (q.hiddenReason) {
      'merged' => t.qaHiddenMergedBody,
      'not_reached' => t.qaHiddenNotReachedBody,
      'off_topic' => t.qaHiddenOffTopicBody,
      _ => t.qaHiddenOtherBody,
    };

String topicLabel(AppLocalizations t, String topic) => switch (topic) {
  'meditation' => t.qaTopicMeditation,
  'daily_life' => t.qaTopicDailyLife,
  'path' => t.qaTopicPath,
  _ => t.qaTopicOther,
};

/// Who asked, as others see it: a name, "Anonymous" (D-20), or "You".
String askerLabel(AppLocalizations t, SessionQuestion q) {
  if (q.mine) return t.qaAskerYou;
  if (q.authorName.isEmpty) return t.qaAskerAnonymous;
  return q.authorName;
}

/// A page with a back (or close) button, a title and optional subtitle.
class SessionScaffold extends StatelessWidget {
  const SessionScaffold({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.close = false,
    this.background = JcfColors.sky25,
    this.bottom,
    this.floatingActionButton,
  });

  final String title;
  final String? subtitle;
  final Widget body;
  final bool close;
  final Color background;
  final Widget? bottom;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: background,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottom,
      body: SafeArea(
        bottom: bottom == null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 16, 6),
              child: Row(
                children: [
                  JcfIconButton(
                    icon: close
                        ? Icons.close_rounded
                        : Icons.arrow_back_rounded,
                    tooltip: close ? t.qaClose : t.back,
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go('/home'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: JcfText.appBar,
                          ),
                        ),
                        if (subtitle != null && subtitle!.isNotEmpty)
                          Text(
                            subtitle!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: JcfText.meta,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

/// A centred message with an optional action: loading errors, empty lists.
class SessionMessage extends StatelessWidget {
  const SessionMessage({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    // The shared empty / error layout (design 22.1, 22.3), compact.
    return JcfStateMessage(
      icon: icon,
      title: title,
      body: body,
      actionLabel: actionLabel,
      onAction: onAction,
      compact: true,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 8),
    );
  }
}

/// The upvote arrow with its count (10.5). Announces the count and what a
/// tap does: "Upvote, 24 upvotes" or "Remove upvote, 38 upvotes".
class UpvoteButton extends StatelessWidget {
  const UpvoteButton({
    super.key,
    required this.count,
    required this.upvoted,
    required this.onPressed,
  });

  final int count;
  final bool upvoted;

  /// Null when this reader cannot vote (their own question, or answered).
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final fg = upvoted ? JcfColors.blue700 : JcfColors.ink500;
    final label = onPressed == null
        ? t.qaUpvoteCount(count)
        : upvoted
        ? t.qaRemoveUpvote(count)
        : t.qaUpvote(count);
    return Semantics(
      container: true,
      button: onPressed != null,
      toggled: onPressed == null ? null : upvoted,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: upvoted ? JcfColors.sky100 : JcfColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(JcfRadii.sm),
          side: BorderSide(color: upvoted ? JcfColors.blue600 : JcfColors.line),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(JcfRadii.sm),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: JcfSpacing.minTap,
              minHeight: JcfSpacing.minTap,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.keyboard_arrow_up_rounded, size: 20, color: fg),
                  Text(
                    '$count',
                    style: JcfText.small.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w800,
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

/// Keeps a list's upvotes in step with taps before the server answers,
/// and puts them back when it refuses.
mixin VoteOverrides<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  final Map<String, ({bool upvoted, int upvotes})> _votes = {};
  final Set<String> _voting = {};

  SessionQuestion withLocalVote(SessionQuestion q) {
    final v = _votes[q.id];
    return v == null ? q : q.withVote(upvoted: v.upvoted, upvotes: v.upvotes);
  }

  /// Toggles the reader's upvote on [q] (already merged with local state).
  Future<void> toggleVote(SessionQuestion q) async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    if (!ref.read(isLoggedInProvider)) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(t.qaSignInToVote),
          action: SnackBarAction(
            label: t.signIn,
            onPressed: () => context.push('/login'),
          ),
        ),
      );
      return;
    }
    if (_voting.contains(q.id)) return;
    _voting.add(q.id);
    final before = (upvoted: q.upvoted, upvotes: q.upvotes);
    setState(
      () => _votes[q.id] = (
        upvoted: !q.upvoted,
        upvotes: q.upvotes + (q.upvoted ? -1 : 1),
      ),
    );
    try {
      final result = await ref
          .read(sessionsRepositoryProvider)
          .vote(q.id, up: !q.upvoted);
      if (mounted) setState(() => _votes[q.id] = result);
    } catch (_) {
      if (!mounted) return;
      setState(() => _votes[q.id] = before);
      messenger.showSnackBar(SnackBar(content: Text(t.qaVoteFailed)));
    } finally {
      _voting.remove(q.id);
    }
  }

  /// Forgets local votes once fresh data arrives from the server.
  void clearLocalVotes() => _votes.clear();
}

/// A question in a queue (10.5, 10.9): the upvote on the start, the text,
/// who asked and, for the reader's own, "Yours" and its state.
class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.question,
    required this.onVote,
    this.onTap,
    this.compact = false,
  });

  final SessionQuestion question;
  final VoidCallback onVote;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final q = question;
    final meta = q.mine
        ? '${t.qaAskerYou} · ${relativeTime(t, localeOf(context), q.createdAt)}'
        : askerLabel(t, q);
    final content = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        UpvoteButton(
          count: q.upvotes,
          upvoted: q.upvoted,
          onPressed: q.votable ? onVote : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                q.text,
                maxLines: compact ? 3 : null,
                overflow: compact ? TextOverflow.ellipsis : null,
                style: JcfText.small.copyWith(
                  color: JcfColors.ink900,
                  fontWeight: FontWeight.w600,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 5),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(meta, style: JcfText.meta),
                  if (q.mine) JcfBadge(label: t.qaYours),
                  if (q.mine && q.status == QuestionStatus.pending)
                    JcfBadge(label: t.qaStatusInReview, tone: JcfTone.orange),
                  if (q.status == QuestionStatus.answered)
                    JcfBadge(label: t.qaStatusAnswered, tone: JcfTone.green),
                ],
              ),
            ],
          ),
        ),
      ],
    );
    if (compact) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: content,
      );
    }
    return JcfCard(
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: content,
    );
  }
}

/// The question being answered right now, pinned above the queue.
class AnsweringNowCard extends StatelessWidget {
  const AnsweringNowCard({super.key, required this.question, this.onTap});

  final SessionQuestion question;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return JcfCard(
      onTap: onTap,
      borderColor: JcfColors.live,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          JcfBadge(label: t.qaAnsweringNow, tone: JcfTone.live, dot: true),
          const SizedBox(height: 6),
          Text(
            question.text,
            style: JcfText.body.copyWith(
              color: JcfColors.ink900,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${askerLabel(t, question)} · ${t.qaUpvoteCount(question.upvotes)}',
            style: JcfText.meta,
          ),
        ],
      ),
    );
  }
}

/// The date tile on a session row: "DEC" over "13".
class SessionDateTile extends StatelessWidget {
  const SessionDateTile({super.key, required this.when});

  final DateTime when;

  @override
  Widget build(BuildContext context) {
    final locale = localeOf(context);
    return ExcludeSemantics(
      child: Container(
        width: 52,
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: JcfColors.sky100,
          borderRadius: BorderRadius.circular(JcfRadii.sm),
        ),
        child: Column(
          children: [
            Text(
              DateFormat.MMM(locale).format(when).toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: JcfText.meta.copyWith(
                color: JcfColors.blue700,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
            Text(
              DateFormat.d(locale).format(when),
              style: JcfText.h3.copyWith(fontSize: 19),
            ),
          ],
        ),
      ),
    );
  }
}
