import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/relative_time.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import 'session_models.dart';
import 'session_widgets.dart';

/// The recording at the moment an answer starts.
String answerRoute(String sessionId, int seconds) =>
    '/sessions/$sessionId/recording?t=$seconds';

/// A page a guest cannot use: why, and Sign in.
class _SignInFirst extends StatelessWidget {
  const _SignInFirst({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return SessionScaffold(
      title: title,
      body: Center(
        child: SessionMessage(
          icon: Icons.lock_outline_rounded,
          title: t.qaSignInToSeeQuestions,
          actionLabel: t.signIn,
          onAction: () => context.push('/login'),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 10.6 Question detail
// ---------------------------------------------------------------------------

/// One question (design 10.6): its state, who asked (or "Anonymous",
/// D-20), the upvote, the answer if there is one, and where it went.
class QuestionDetailScreen extends ConsumerStatefulWidget {
  const QuestionDetailScreen({super.key, required this.questionId});

  final String questionId;

  @override
  ConsumerState<QuestionDetailScreen> createState() =>
      _QuestionDetailScreenState();
}

class _QuestionDetailScreenState extends ConsumerState<QuestionDetailScreen>
    with VoteOverrides {
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(questionDetailProvider(widget.questionId));
    final loaded = async.asData?.value;
    if (loaded == null) {
      return SessionScaffold(
        title: t.qaQuestionTitle,
        background: JcfColors.white,
        body: Center(
          child: async.hasError
              ? SessionMessage(
                  icon: Icons.search_off_rounded,
                  title: async.error is SessionNotFound
                      ? t.qaQuestionNotFound
                      : t.qaLoadError,
                  actionLabel: async.error is SessionNotFound
                      ? null
                      : t.learnRetryLoad,
                  onAction: () =>
                      ref.invalidate(questionDetailProvider(widget.questionId)),
                )
              : const CircularProgressIndicator(),
        ),
      );
    }
    final q = withLocalVote(loaded);
    final locale = localeOf(context);
    final (badge, tone) = questionStatusBadge(t, q);
    final meta = [
      askerLabel(t, q),
      t.qaAskedOn(DateFormat.MMMd(locale).format(q.createdAt)),
      if (q.topic.isNotEmpty) topicLabel(t, q.topic),
    ].join(' · ');

    final steps = <(String, DateTime?)>[
      (t.qaStepSent, q.createdAt),
      if (q.approvedAt != null) (t.qaStepApproved, q.approvedAt),
      if (q.status == QuestionStatus.answered) (t.qaStepAnswered, q.answeredAt),
      if (q.status == QuestionStatus.hidden)
        (hiddenReasonBadge(t, q.hiddenReason), null),
    ];

    return SessionScaffold(
      title: t.qaQuestionTitle,
      background: JcfColors.white,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: JcfBadge(label: badge, tone: tone),
          ),
          const SizedBox(height: 12),
          Text(q.text, style: JcfText.h3.copyWith(fontSize: 19, height: 1.4)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: Text(meta, style: JcfText.meta)),
              const SizedBox(width: 8),
              UpvoteButton(
                count: q.upvotes,
                upvoted: q.upvoted,
                onPressed: q.votable ? () => toggleVote(q) : null,
              ),
            ],
          ),
          if (q.status == QuestionStatus.answered &&
              q.answerAtSeconds != null) ...[
            const SizedBox(height: 14),
            _AnswerCard(question: q),
            const SizedBox(height: 10),
            JcfButton(
              label: t.qaWatchTheAnswer,
              variant: JcfButtonVariant.soft,
              icon: Icons.play_arrow_rounded,
              onPressed: () =>
                  context.push(answerRoute(q.sessionId, q.answerAtSeconds!)),
            ),
          ],
          if (q.answerText.isNotEmpty) ...[
            const SizedBox(height: 14),
            JcfNote(
              icon: Icons.chat_bubble_outline_rounded,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.qaWrittenAnswer,
                    style: JcfText.small.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(q.answerText),
                ],
              ),
            ),
          ],
          if (q.mine && q.status == QuestionStatus.hidden) ...[
            const SizedBox(height: 14),
            JcfNote(
              tone: JcfTone.orange,
              icon: Icons.info_outline_rounded,
              child: Text(
                q.hiddenNote.isEmpty
                    ? hiddenReasonText(t, q)
                    : '${hiddenReasonText(t, q)} ${q.hiddenNote}',
              ),
            ),
          ],
          const SizedBox(height: 20),
          Text(
            t.qaWhereItWent.toUpperCase(),
            style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
          ),
          const SizedBox(height: 8),
          for (final (i, (label, at)) in steps.indexed)
            _Step(
              label: label,
              when: at == null
                  ? ''
                  : '${DateFormat.MMMEd(locale).format(at)}, '
                        '${DateFormat.jm(locale).format(at)}',
              last: i == steps.length - 1,
              done: q.status != QuestionStatus.hidden || i < steps.length - 1,
            ),
        ],
      ),
    );
  }
}

class _AnswerCard extends StatelessWidget {
  const _AnswerCard({required this.question});

  final SessionQuestion question;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final at = clockStamp(Duration(seconds: question.answerAtSeconds!));
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [JcfColors.cosmic900, JcfColors.cosmic600],
        ),
        borderRadius: BorderRadius.circular(JcfRadii.lg),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.play_circle_fill_rounded,
            color: Colors.white,
            size: 36,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.qaAnsweredAt(at),
                  style: JcfText.body.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  t.qaInTheRecording,
                  style: JcfText.small.copyWith(color: const Color(0xFFDCE6FF)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.label,
    required this.when,
    required this.last,
    required this.done,
  });

  final String label;
  final String when;
  final bool last;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: done ? JcfColors.green : JcfColors.ink400,
                shape: BoxShape.circle,
              ),
              child: Icon(
                done ? Icons.check_rounded : Icons.remove_rounded,
                size: 16,
                color: Colors.white,
              ),
            ),
            if (!last) Container(width: 2, height: 22, color: JcfColors.green),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 8),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: label,
                    style: const TextStyle(
                      color: JcfColors.ink900,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (when.isNotEmpty) TextSpan(text: ' · $when'),
                ],
              ),
              style: JcfText.small.copyWith(color: JcfColors.ink700),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 10.8 My questions
// ---------------------------------------------------------------------------

enum _MyTab { waiting, answered, notShown }

/// Every question the reader sent (design 10.8): waiting (in review or in
/// the queue), answered, and not shown — each not-shown one with a reason
/// and somewhere to go next. One still in review can be edited or
/// withdrawn.
class MyQuestionsScreen extends ConsumerStatefulWidget {
  const MyQuestionsScreen({super.key});

  @override
  ConsumerState<MyQuestionsScreen> createState() => _MyQuestionsScreenState();
}

class _MyQuestionsScreenState extends ConsumerState<MyQuestionsScreen> {
  _MyTab _tab = _MyTab.waiting;

  Future<void> _withdraw(SessionQuestion q) async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.qaWithdrawTitle),
        content: Text(t.qaWithdrawBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.qaKeepIt),
          ),
          TextButton(
            key: const ValueKey('withdraw-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.qaWithdraw),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(sessionsRepositoryProvider).withdraw(q.id);
      ref.invalidate(myQuestionsProvider);
      messenger.showSnackBar(SnackBar(content: Text(t.qaWithdrawn)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(t.genericError)));
    }
  }

  Future<void> _edit(SessionQuestion q) async {
    final changed = await context.push<bool>(
      '/sessions/${q.sessionId}/ask',
      extra: q,
    );
    if (changed == true) ref.invalidate(myQuestionsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) {
      return _SignInFirst(title: t.qaMyQuestionsTitle);
    }
    final async = ref.watch(myQuestionsProvider);
    final all = async.asData?.value;
    bool inTab(SessionQuestion q, _MyTab tab) => switch (tab) {
      _MyTab.waiting =>
        q.status == QuestionStatus.pending ||
            q.status == QuestionStatus.approved,
      _MyTab.answered => q.status == QuestionStatus.answered,
      _MyTab.notShown => q.status == QuestionStatus.hidden,
    };
    final waiting = all?.where((q) => inTab(q, _MyTab.waiting)).length ?? 0;
    final shown = [
      for (final q in all ?? const <SessionQuestion>[])
        if (inTab(q, _tab)) q,
    ];

    return SessionScaffold(
      title: t.qaMyQuestionsTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: JcfSegmented<_MyTab>(
              segments: [
                (_MyTab.waiting, t.qaTabWaiting(waiting)),
                (_MyTab.answered, t.qaTabAnswered),
                (_MyTab.notShown, t.qaTabNotShown),
              ],
              selected: _tab,
              onChanged: (v) => setState(() => _tab = v),
            ),
          ),
          Expanded(
            child: all == null
                ? Center(
                    child: async.hasError
                        ? SessionMessage(
                            icon: Icons.wifi_off_rounded,
                            title: t.qaLoadError,
                            actionLabel: t.learnRetryLoad,
                            onAction: () => ref.invalidate(myQuestionsProvider),
                          )
                        : const CircularProgressIndicator(),
                  )
                : RefreshIndicator(
                    onRefresh: () async => ref.invalidate(myQuestionsProvider),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                      children: [
                        if (shown.isEmpty)
                          SessionMessage(
                            icon: Icons.forum_outlined,
                            title: t.qaMyQuestionsEmpty,
                            body: _tab == _MyTab.waiting
                                ? t.qaMyQuestionsEmptyBody
                                : null,
                          ),
                        for (final q in shown) ...[
                          _MyQuestionCard(
                            question: q,
                            onEdit: () => _edit(q),
                            onWithdraw: () => _withdraw(q),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _MyQuestionCard extends StatelessWidget {
  const _MyQuestionCard({
    required this.question,
    required this.onEdit,
    required this.onWithdraw,
  });

  final SessionQuestion question;
  final VoidCallback onEdit;
  final VoidCallback onWithdraw;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final q = question;
    final (badge, tone) = questionStatusBadge(t, q);
    final hidden = q.status == QuestionStatus.hidden;
    final merged = q.mergedInto;
    return JcfCard(
      key: ValueKey('my-question-${q.id}'),
      color: hidden ? const Color(0xFFFAFBFE) : JcfColors.white,
      padding: const EdgeInsets.all(14),
      onTap: hidden ? null : () => context.push('/sessions/questions/${q.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: JcfBadge(label: badge, tone: tone),
              ),
              const Spacer(),
              if (q.status == QuestionStatus.approved)
                Text(
                  t.qaUpvoteCount(q.upvotes),
                  style: JcfText.small.copyWith(
                    color: JcfColors.blue700,
                    fontWeight: FontWeight.w800,
                  ),
                )
              else
                Flexible(
                  child: Text(
                    t.qaSentAgo(relativeTime(t, locale, q.createdAt)),
                    style: JcfText.meta,
                    textAlign: TextAlign.end,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            q.text,
            style: JcfText.small.copyWith(
              color: hidden ? JcfColors.ink500 : JcfColors.ink900,
              fontWeight: FontWeight.w600,
              height: 1.45,
            ),
          ),
          if (q.session case final s?) ...[
            const SizedBox(height: 6),
            Text(
              '${s.title} · ${DateFormat.MMMEd(locale).format(s.startsAt)}',
              style: JcfText.meta,
            ),
          ],
          if (hidden) ...[
            const SizedBox(height: 6),
            Text(
              q.hiddenNote.isEmpty
                  ? hiddenReasonText(t, q)
                  : '${hiddenReasonText(t, q)} ${q.hiddenNote}',
              style: JcfText.small.copyWith(color: JcfColors.ink700),
            ),
            if (merged != null &&
                merged.answered &&
                merged.answerAtSeconds != null)
              TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, JcfSpacing.minTap),
                ),
                onPressed: () => context.push(
                  answerRoute(q.sessionId, merged.answerAtSeconds!),
                ),
                child: Text(t.qaWatchThatAnswer, style: JcfText.link),
              ),
          ],
          if (q.status == QuestionStatus.pending) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                JcfButton(
                  key: ValueKey('my-question-edit-${q.id}'),
                  label: t.qaEdit,
                  size: JcfButtonSize.small,
                  variant: JcfButtonVariant.soft,
                  expand: false,
                  onPressed: onEdit,
                ),
                JcfButton(
                  key: ValueKey('my-question-withdraw-${q.id}'),
                  label: t.qaWithdraw,
                  size: JcfButtonSize.small,
                  variant: JcfButtonVariant.ghost,
                  expand: false,
                  onPressed: onWithdraw,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 10.7 Upvoted questions
// ---------------------------------------------------------------------------

/// Questions the reader upvoted (design 10.7), grouped by session, with
/// where each stands and a way to the answer.
class UpvotedQuestionsScreen extends ConsumerWidget {
  const UpvotedQuestionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) {
      return _SignInFirst(title: t.qaUpvotedTitle);
    }
    final locale = localeOf(context);
    final async = ref.watch(upvotedQuestionsProvider);
    final all = async.asData?.value;
    final groups = <String, List<SessionQuestion>>{};
    for (final q in all ?? const <SessionQuestion>[]) {
      groups.putIfAbsent(q.sessionId, () => []).add(q);
    }

    return SessionScaffold(
      title: t.qaUpvotedTitle,
      body: all == null
          ? Center(
              child: async.hasError
                  ? SessionMessage(
                      icon: Icons.wifi_off_rounded,
                      title: t.qaLoadError,
                      actionLabel: t.learnRetryLoad,
                      onAction: () => ref.invalidate(upvotedQuestionsProvider),
                    )
                  : const CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: () async => ref.invalidate(upvotedQuestionsProvider),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                children: [
                  if (all.isEmpty)
                    SessionMessage(
                      icon: Icons.thumb_up_alt_outlined,
                      title: t.qaUpvotedEmpty,
                    ),
                  for (final rows in groups.values) ...[
                    const SizedBox(height: 10),
                    Text(
                      rows.first.session == null
                          ? ''
                          : '${rows.first.session!.title} · '
                                '${DateFormat.MMMEd(locale).format(rows.first.session!.startsAt)}',
                      style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
                    ),
                    const SizedBox(height: 6),
                    for (final q in rows) ...[
                      _UpvotedCard(question: q),
                      const SizedBox(height: 8),
                    ],
                  ],
                  const SizedBox(height: 8),
                  Text(
                    t.qaUpvoteOnceNote,
                    textAlign: TextAlign.center,
                    style: JcfText.meta,
                  ),
                ],
              ),
            ),
    );
  }
}

class _UpvotedCard extends StatelessWidget {
  const _UpvotedCard({required this.question});

  final SessionQuestion question;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final q = question;
    final (badge, tone) = questionStatusBadge(t, q);
    final watch =
        q.status == QuestionStatus.answered && q.answerAtSeconds != null;
    return JcfCard(
      padding: const EdgeInsets.all(14),
      onTap: () => watch
          ? context.push(answerRoute(q.sessionId, q.answerAtSeconds!))
          : context.push('/sessions/questions/${q.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            q.text,
            style: JcfText.small.copyWith(
              color: JcfColors.ink900,
              fontWeight: FontWeight.w600,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Flexible(
                child: JcfBadge(label: badge, tone: tone),
              ),
              const SizedBox(width: 8),
              const Spacer(),
              Flexible(
                child: Text(
                  watch
                      ? t.qaWatchAt(
                          clockStamp(Duration(seconds: q.answerAtSeconds!)),
                        )
                      : t.qaUpvoteCount(q.upvotes),
                  textAlign: TextAlign.end,
                  style: JcfText.small.copyWith(
                    fontWeight: FontWeight.w700,
                    color: watch ? JcfColors.blue700 : JcfColors.ink500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
