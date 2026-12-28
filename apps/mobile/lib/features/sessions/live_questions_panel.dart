import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import 'session_models.dart';
import 'session_widgets.dart';

/// The live player's Questions tab (design 10.9, resolving D-99): who is
/// being answered, what is up next (with upvotes) and a box to ask. Polls
/// while the tab is on screen (D-18).
class LiveQuestionsPanel extends ConsumerStatefulWidget {
  const LiveQuestionsPanel({
    super.key,
    required this.sessionId,
    required this.enabled,
    this.hostName = '',
    this.pollInterval = const Duration(seconds: 15),
  });

  final String sessionId;

  /// Whether the session takes questions at all.
  final bool enabled;
  final String hostName;
  final Duration pollInterval;

  @override
  ConsumerState<LiveQuestionsPanel> createState() => _LiveQuestionsPanelState();
}

class _LiveQuestionsPanelState extends ConsumerState<LiveQuestionsPanel>
    with VoteOverrides {
  final _input = TextEditingController();
  Timer? _poll;
  bool _sending = false;

  (String, QuestionSort) get _key => (widget.sessionId, QuestionSort.top);

  @override
  void initState() {
    super.initState();
    if (widget.enabled) {
      _poll = Timer.periodic(widget.pollInterval, (_) {
        if (!mounted) return;
        clearLocalVotes();
        ref.invalidate(sessionQuestionsProvider(_key));
      });
    }
  }

  @override
  void dispose() {
    _poll?.cancel();
    _input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    if (!ref.read(isLoggedInProvider)) {
      messenger.showSnackBar(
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
    setState(() => _sending = true);
    try {
      await ref
          .read(sessionsRepositoryProvider)
          .ask(widget.sessionId, text: text);
      _input.clear();
      messenger.showSnackBar(SnackBar(content: Text(t.qaQuestionSent)));
      ref.invalidate(sessionQuestionsProvider(_key));
    } on QuestionRejected catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e.tooMany ? t.qaQuestionTooMany : t.qaQuestionRejected),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(t.genericError)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (!widget.enabled) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SessionMessage(
            icon: Icons.forum_outlined,
            title: t.qaLiveQuestionsOff,
            body: t.qaLiveQuestionsOffBody,
          ),
        ],
      );
    }
    final async = ref.watch(sessionQuestionsProvider(_key));
    final page = async.asData?.value;
    final rows = [
      for (final q in page?.questions ?? const <SessionQuestion>[])
        withLocalVote(q),
    ];
    final open = page?.open ?? true;
    final answering = page?.answeringNow;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: page == null
              ? (async.hasError
                    ? ListView(
                        children: [
                          SessionMessage(
                            icon: Icons.wifi_off_rounded,
                            title: t.qaLoadError,
                            actionLabel: t.learnRetryLoad,
                            onAction: () =>
                                ref.invalidate(sessionQuestionsProvider(_key)),
                          ),
                        ],
                      )
                    : const Center(child: CircularProgressIndicator()))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  children: [
                    if (answering != null) ...[
                      Container(
                        key: const ValueKey('live-answering-now'),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0F0),
                          borderRadius: BorderRadius.circular(JcfRadii.md),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (widget.hostName.isEmpty
                                      ? t.qaAnsweringNow
                                      : t.qaHostIsAnswering(widget.hostName))
                                  .toUpperCase(),
                              style: JcfText.eyebrow.copyWith(
                                color: const Color(0xFFB4232F),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              answering.text,
                              style: JcfText.body.copyWith(
                                color: JcfColors.ink900,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Text(
                      t.qaUpNext.toUpperCase(),
                      style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
                    ),
                    const SizedBox(height: 6),
                    if (rows.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(t.qaNoQuestions, style: JcfText.small),
                      )
                    else
                      for (final q in rows) ...[
                        QuestionCard(
                          key: ValueKey('live-question-${q.id}'),
                          question: q,
                          compact: true,
                          onVote: () => toggleVote(q),
                        ),
                        const Divider(height: 1, color: JcfColors.line),
                      ],
                  ],
                ),
        ),
        if (open)
          Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: JcfColors.line)),
            ),
            padding: EdgeInsets.fromLTRB(
              16,
              10,
              16,
              10 + MediaQuery.paddingOf(context).bottom,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('live-question-input'),
                    controller: _input,
                    maxLength: questionMaxLength,
                    minLines: 1,
                    maxLines: 3,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: widget.hostName.isEmpty
                          ? t.qaAskHint
                          : t.qaAskHostHint(widget.hostName),
                      filled: true,
                      fillColor: JcfColors.sky25,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(JcfRadii.pill),
                        borderSide: const BorderSide(color: JcfColors.line),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(JcfRadii.pill),
                        borderSide: const BorderSide(color: JcfColors.line),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filled(
                  key: const ValueKey('live-question-send'),
                  tooltip: t.qaSendQuestion,
                  constraints: const BoxConstraints(
                    minWidth: JcfSpacing.minTap,
                    minHeight: JcfSpacing.minTap,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: JcfColors.blue600,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _sending ? null : _send,
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
