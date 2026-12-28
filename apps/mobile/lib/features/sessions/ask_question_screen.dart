import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import 'session_models.dart';
import 'session_widgets.dart';

/// Ask a question (design 10.4), or edit one still in review (10.8).
/// Questions can be sent days ahead; the team reviews each before it joins
/// the queue. Asking anonymously hides the name from other people, never
/// from the hosts (D-20) — the switch says exactly that. Pops `true` once
/// sent.
class AskQuestionScreen extends ConsumerStatefulWidget {
  const AskQuestionScreen({super.key, required this.sessionId, this.editing});

  final String sessionId;

  /// The reader's own question in review, when editing.
  final SessionQuestion? editing;

  @override
  ConsumerState<AskQuestionScreen> createState() => _AskQuestionScreenState();
}

class _AskQuestionScreenState extends ConsumerState<AskQuestionScreen> {
  late final _text = TextEditingController(text: widget.editing?.text ?? '');
  late String _topic = widget.editing?.topic ?? '';
  late bool _anonymous = widget.editing?.isAnonymous ?? false;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final t = AppLocalizations.of(context)!;
    final text = _text.text.trim();
    if (text.isEmpty) {
      setState(() => _error = t.qaQuestionEmpty);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    setState(() {
      _sending = true;
      _error = null;
    });
    final repo = ref.read(sessionsRepositoryProvider);
    try {
      if (widget.editing case final q?) {
        await repo.edit(q.id, text: text, topic: _topic, anonymous: _anonymous);
        messenger.showSnackBar(SnackBar(content: Text(t.qaQuestionUpdated)));
      } else {
        await repo.ask(
          widget.sessionId,
          text: text,
          topic: _topic,
          anonymous: _anonymous,
        );
        messenger.showSnackBar(SnackBar(content: Text(t.qaQuestionSent)));
      }
      ref.invalidate(myQuestionsProvider);
      ref.invalidate(sessionDetailProvider(widget.sessionId));
      router.canPop() ? router.pop(true) : router.go('/sessions');
    } on QuestionRejected catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = e.tooMany ? t.qaQuestionTooMany : t.qaQuestionRejected;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _sending = false);
      messenger.showSnackBar(SnackBar(content: Text(t.genericError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final loggedIn = ref.watch(isLoggedInProvider);
    final session = ref
        .watch(sessionDetailProvider(widget.sessionId))
        .asData
        ?.value;
    final length = _text.text.characters.length;
    final topics = [
      for (final key in questionTopics) (key, topicLabel(t, key)),
    ];

    if (!loggedIn) {
      return SessionScaffold(
        title: t.qaAskTitle,
        close: true,
        background: JcfColors.white,
        body: Center(
          child: SessionMessage(
            icon: Icons.lock_outline_rounded,
            title: t.qaSignInToAsk,
            actionLabel: t.signIn,
            onAction: () => context.push('/login'),
          ),
        ),
      );
    }

    return SessionScaffold(
      title: widget.editing == null ? t.qaAskTitle : t.qaEditTitle,
      close: true,
      background: JcfColors.white,
      bottom: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            8,
            16,
            10 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              JcfButton(
                key: const ValueKey('ask-send'),
                label: widget.editing == null
                    ? t.qaSendQuestion
                    : t.qaSaveChanges,
                loading: _sending,
                onPressed: _sending || length > questionMaxLength
                    ? null
                    : _send,
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        children: [
          if (session != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: JcfColors.sky50,
                  borderRadius: BorderRadius.circular(JcfRadii.sm),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.videocam_rounded,
                      size: 18,
                      color: JcfColors.purple,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '${session.title} · ${sessionDayTime(localeOf(context), session.startsAt)}',
                        style: JcfText.small.copyWith(
                          color: const Color(0xFF1E2F66),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 14),
          JcfTextField(
            key: const ValueKey('ask-text'),
            label: t.qaYourQuestion,
            hint: t.qaYourQuestionHint,
            controller: _text,
            maxLines: 6,
            keyboardType: TextInputType.multiline,
            errorText: _error,
          ),
          const SizedBox(height: 4),
          Semantics(
            liveRegion: true,
            child: Text(
              t.qaCharacterCount(length, questionMaxLength),
              textAlign: TextAlign.end,
              style: JcfText.meta.copyWith(
                color: length > questionMaxLength
                    ? JcfColors.rose
                    : JcfColors.ink400,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            t.qaTopic,
            style: JcfText.small.copyWith(
              color: JcfColors.ink900,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (key, label) in topics)
                JcfChip(
                  label: label,
                  selected: _topic == key,
                  onTap: () =>
                      setState(() => _topic = _topic == key ? '' : key),
                ),
            ],
          ),
          const SizedBox(height: 16),
          JcfCard(
            flat: true,
            padding: EdgeInsets.zero,
            child: JcfListRow(
              key: const ValueKey('ask-anonymous'),
              title: t.qaAskAnonymously,
              subtitle: t.qaAskAnonymouslyBody,
              trailing: JcfSwitch(
                value: _anonymous,
                semanticsLabel: t.qaAskAnonymously,
                onChanged: (v) => setState(() => _anonymous = v),
              ),
              onTap: () => setState(() => _anonymous = !_anonymous),
            ),
          ),
          const SizedBox(height: 16),
          Text(t.qaReviewNote, style: JcfText.meta),
        ],
      ),
    );
  }
}
