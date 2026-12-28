import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../events/event_reminders.dart' show eventClockProvider;
import 'session_models.dart';
import 'session_widgets.dart';

/// How often a queue is re-read while its session runs (no sockets,
/// D-18).
const questionsPollInterval = Duration(seconds: 20);

/// The questions queue (design 10.5): Top, New and Answered; the one
/// being answered pinned above; upvote on each; the reader's own marked
/// "Yours" (and "In review" until approved).
class QuestionsScreen extends ConsumerStatefulWidget {
  const QuestionsScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  ConsumerState<QuestionsScreen> createState() => _QuestionsScreenState();
}

class _QuestionsScreenState extends ConsumerState<QuestionsScreen>
    with VoteOverrides {
  QuestionSort _sort = QuestionSort.top;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _poll = Timer.periodic(questionsPollInterval, (_) {
      if (!mounted) return;
      final s = ref.read(sessionDetailProvider(widget.sessionId)).asData?.value;
      final now = ref.read(eventClockProvider)();
      // Only while the session runs; ahead of time the queue barely moves.
      if (s != null && s.join.openAt(now)) _refresh();
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  void _refresh() {
    clearLocalVotes();
    ref.invalidate(sessionQuestionsProvider((widget.sessionId, _sort)));
  }

  Future<void> _ask() async {
    final t = AppLocalizations.of(context)!;
    if (!ref.read(isLoggedInProvider)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t.qaSignInToAsk),
          action: SnackBarAction(
            label: t.signIn,
            onPressed: () => context.push('/login'),
          ),
        ),
      );
      return;
    }
    final sent = await context.push<bool>('/sessions/${widget.sessionId}/ask');
    if (sent == true && mounted) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final session = ref
        .watch(sessionDetailProvider(widget.sessionId))
        .asData
        ?.value;
    final async = ref.watch(
      sessionQuestionsProvider((widget.sessionId, _sort)),
    );
    final page = async.asData?.value;
    final open = page?.open ?? session?.questionsOpen ?? false;
    final answered = page?.answeredCount ?? session?.answeredCount ?? 0;
    final subtitle = session == null
        ? null
        : '${session.title} · ${t.qaAskedCount(page?.count ?? session.questionCount)}';

    Widget body;
    if (page == null) {
      body = async.hasError
          ? ListView(
              children: [
                SessionMessage(
                  icon: Icons.wifi_off_rounded,
                  title: t.qaLoadError,
                  actionLabel: t.learnRetryLoad,
                  onAction: _refresh,
                ),
              ],
            )
          : const Center(child: CircularProgressIndicator());
    } else {
      final rows = [for (final q in page.questions) withLocalVote(q)];
      body = RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          children: [
            if (page.answeringNow != null &&
                _sort != QuestionSort.answered) ...[
              AnsweringNowCard(
                question: page.answeringNow!,
                onTap: () => context.push(
                  '/sessions/questions/${page.answeringNow!.id}',
                ),
              ),
              const SizedBox(height: 10),
            ],
            if (rows.isEmpty)
              SessionMessage(
                icon: Icons.forum_outlined,
                title: _sort == QuestionSort.answered
                    ? t.qaNoAnswered
                    : t.qaNoQuestions,
                body: open && _sort != QuestionSort.answered
                    ? t.qaNoQuestionsBody
                    : null,
              )
            else
              for (final q in rows) ...[
                QuestionCard(
                  key: ValueKey('question-${q.id}'),
                  question: q,
                  onVote: () => toggleVote(q),
                  onTap: () => context.push('/sessions/questions/${q.id}'),
                ),
                const SizedBox(height: 10),
              ],
          ],
        ),
      );
    }

    return SessionScaffold(
      title: t.qaQuestionsTitle,
      subtitle: subtitle,
      floatingActionButton: open
          ? FloatingActionButton.extended(
              key: const ValueKey('questions-ask'),
              onPressed: _ask,
              backgroundColor: JcfColors.blue600,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: Text(t.qaAsk),
            )
          : null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: JcfSegmented<QuestionSort>(
              segments: [
                (QuestionSort.top, t.qaSortTop),
                (QuestionSort.newest, t.qaSortNew),
                (QuestionSort.answered, t.qaSortAnswered(answered)),
              ],
              selected: _sort,
              onChanged: (v) => setState(() {
                clearLocalVotes();
                _sort = v;
              }),
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
