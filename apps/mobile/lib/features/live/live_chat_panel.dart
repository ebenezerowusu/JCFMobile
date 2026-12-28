import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import 'live_models.dart';

/// Keep memory bounded during a long session.
const _maxRetained = 200;

/// Live chat.
///
/// Transport note: the backend has no socket layer yet, so this polls with
/// a cursor. Everything above [_LiveChatTransport] is transport-agnostic —
/// swapping in a Channels consumer means replacing this one class.
class LiveChatPanel extends ConsumerStatefulWidget {
  const LiveChatPanel({super.key, required this.eventId, required this.config});

  final String eventId;
  final LiveChatConfig config;

  @override
  ConsumerState<LiveChatPanel> createState() => _LiveChatPanelState();
}

class _LiveChatPanelState extends ConsumerState<LiveChatPanel> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _messages = <LiveChatMessage>[];
  LiveChatMessage? _pinned;
  Timer? _poll;

  /// The newest message seen. JIVA's ids are time-ordered, so the later
  /// id sorts last.
  String? _cursor;

  static String? _later(String? a, String b) =>
      a == null || b.compareTo(a) > 0 ? b : a;
  bool _forbidden = false;
  bool _sending = false;
  DateTime? _lastSentAt;

  /// Seconds left before slow mode lets this member post again (design
  /// 9.7 shows it on the send button); ticks only while waiting.
  int _slowWait = 0;
  Timer? _slowTick;

  @override
  void initState() {
    super.initState();
    if (widget.config.enabled) {
      _refresh();
      // Chat connects independently of playback.
      _poll = Timer.periodic(
        const Duration(seconds: 5),
        (_) => _refresh(incremental: true),
      );
    }
  }

  @override
  void dispose() {
    _poll?.cancel();
    _slowTick?.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _refresh({bool incremental = false}) async {
    try {
      final page = await ref
          .read(liveRepositoryProvider)
          .chat(widget.eventId, after: incremental ? _cursor : null);
      if (!mounted) return;
      setState(() {
        _forbidden = false;
        _pinned = page.pinned;
        if (incremental) {
          _messages.addAll(page.messages);
        } else {
          _messages
            ..clear()
            ..addAll(page.messages);
        }
        // Drop a pending copy once the server returns the real message.
        _messages.removeWhere(
          (m) => m.pending && page.messages.any((s) => s.text == m.text),
        );
        if (_messages.length > _maxRetained) {
          _messages.removeRange(0, _messages.length - _maxRetained);
        }
        if (_messages.isNotEmpty) {
          _cursor = _messages
              .where((m) => !m.pending)
              .fold<String?>(_cursor, (acc, m) => _later(acc, m.id));
        }
      });
      if (page.messages.isNotEmpty) _scrollToEnd();
    } on LiveChatForbidden {
      if (mounted) setState(() => _forbidden = true);
    } catch (_) {
      // A dropped poll is not worth interrupting the viewer.
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  Future<void> _send() async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;

    if (!ref.read(isLoggedInProvider)) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(t.signInToParticipate),
          action: SnackBarAction(
            label: t.signIn,
            onPressed: () => context.push('/login'),
          ),
        ),
      );
      return;
    }

    // Local slow-mode guard; the server enforces the real one.
    final slow = Duration(seconds: widget.config.slowModeSeconds);
    if (_lastSentAt != null && slow > Duration.zero) {
      final waited = DateTime.now().difference(_lastSentAt!);
      if (waited < slow) {
        messenger.showSnackBar(
          SnackBar(content: Text(t.slowModeOn((slow - waited).inSeconds + 1))),
        );
        return;
      }
    }

    final optimistic = LiveChatMessage(
      id: 'pending-${DateTime.now().millisecondsSinceEpoch}',
      displayName: '',
      role: 'participant',
      text: text,
      deleted: false,
      pinned: false,
      createdAt: DateTime.now(),
      pending: true,
    );
    setState(() {
      _messages.add(optimistic);
      _sending = true;
      _input.clear();
    });
    _scrollToEnd();

    try {
      final sent = await ref
          .read(liveRepositoryProvider)
          .send(widget.eventId, text);
      if (!mounted) return;
      setState(() {
        final index = _messages.indexOf(optimistic);
        if (index >= 0) _messages[index] = sent;
        _cursor = _later(_cursor, sent.id);
        _lastSentAt = DateTime.now();
      });
      _startSlowWait(widget.config.slowModeSeconds);
    } on DioException catch (error) {
      if (!mounted) return;
      final retry = error.response?.data is Map
          ? (error.response!.data as Map)['retry_after']
          : null;
      setState(() {
        final index = _messages.indexOf(optimistic);
        if (index >= 0) {
          _messages[index] = LiveChatMessage(
            id: optimistic.id,
            displayName: optimistic.displayName,
            role: optimistic.role,
            text: optimistic.text,
            deleted: false,
            pinned: false,
            createdAt: optimistic.createdAt,
            failed: true,
          );
        }
      });
      messenger.showSnackBar(
        SnackBar(
          content: Text(retry is int ? t.slowModeOn(retry) : t.genericError),
        ),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _report(LiveChatMessage message) async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(liveRepositoryProvider).report(widget.eventId, message.id);
      messenger.showSnackBar(SnackBar(content: Text(t.messageReported)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(t.genericError)));
    }
  }

  Future<void> _block(LiveChatMessage message) async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final contactId = message.contactId;
    if (contactId == null) return;
    try {
      await ref.read(liveRepositoryProvider).block(widget.eventId, message.id);
      if (!mounted) return;
      setState(() => _messages.removeWhere((m) => m.contactId == contactId));
      messenger.showSnackBar(SnackBar(content: Text(t.userBlocked)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(t.genericError)));
    }
  }

  void _startSlowWait(int seconds) {
    _slowTick?.cancel();
    if (seconds <= 0) return;
    setState(() => _slowWait = seconds);
    _slowTick = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      setState(() => _slowWait = _slowWait > 0 ? _slowWait - 1 : 0);
      if (_slowWait == 0) timer.cancel();
    });
  }

  Future<void> _copy(LiveChatMessage message) async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: message.text));
    messenger.showSnackBar(SnackBar(content: Text(t.liveChatCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final loggedIn = ref.watch(isLoggedInProvider);

    if (!widget.config.enabled) {
      return _Notice(text: t.chatClosed);
    }
    if (_forbidden || (!loggedIn && !widget.config.visibleToGuests)) {
      return _Notice(text: t.signInToParticipate, showSignIn: true);
    }

    return Column(
      children: [
        if (_pinned case final pinned?)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            color: JcfColors.sky50,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.push_pin_rounded,
                  size: 15,
                  color: JcfColors.blue600,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (pinned.displayName.isNotEmpty)
                        Text(
                          pinned.displayName,
                          style: JcfText.small.copyWith(
                            color: JcfColors.ink900,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      if (pinned.role != 'participant')
                        JcfBadge(label: t.liveChatHost, tone: JcfTone.blue),
                      Text(
                        pinned.text,
                        style: JcfText.small.copyWith(
                          color: JcfColors.ink900,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: _messages.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      t.joinTheConversation,
                      textAlign: TextAlign.center,
                      style: JcfText.small,
                    ),
                  ),
                )
              : ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(20, 12, 8, 12),
                  itemCount: _messages.length,
                  itemBuilder: (context, i) => _MessageTile(
                    message: _messages[i],
                    onCopy: () => _copy(_messages[i]),
                    onReport: () => _report(_messages[i]),
                    onBlock: () => _block(_messages[i]),
                  ),
                ),
        ),
        // Slow mode is announced, never silently enforced (design 9.7).
        if (widget.config.slowModeSeconds > 0 && !widget.config.readOnly)
          Semantics(
            liveRegion: true,
            child: Container(
              key: const ValueKey('live-chat-slow-mode'),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              color: JcfColors.orange50,
              child: Text(
                t.liveChatSlowModeBanner(widget.config.slowModeSeconds),
                style: JcfText.small.copyWith(color: JcfColors.warnInk),
              ),
            ),
          ),
        DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: JcfColors.sky100)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
              child: widget.config.readOnly
                  ? Text(
                      t.chatReadOnly,
                      textAlign: TextAlign.center,
                      style: JcfText.small,
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _input,
                            maxLength: widget.config.maxMessageLength,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _send(),
                            style: JcfText.body.copyWith(
                              color: JcfColors.ink900,
                            ),
                            decoration: InputDecoration(
                              hintText: loggedIn
                                  ? t.liveChatHint
                                  : t.signInToParticipate,
                              hintStyle: JcfText.body.copyWith(
                                color: JcfColors.ink400,
                              ),
                              counterText: '',
                              isDense: true,
                              filled: true,
                              fillColor: JcfColors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 13,
                              ),
                              enabledBorder: _pill(JcfColors.line),
                              border: _pill(JcfColors.line),
                              focusedBorder: _pill(JcfColors.blue600),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        _SendButton(
                          label: _slowWait > 0
                              ? t.liveChatSendIn(_slowWait)
                              : t.sendMessage,
                          wait: _slowWait,
                          onPressed: _sending || _slowWait > 0 ? null : _send,
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }

  static OutlineInputBorder _pill(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(JcfRadii.pill),
    borderSide: BorderSide(color: color, width: 1.5),
  );
}

/// The round blue send button, labelled for screen readers.
class _SendButton extends StatelessWidget {
  const _SendButton({
    required this.label,
    required this.onPressed,
    this.wait = 0,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Seconds of slow mode left; shown in place of the icon.
  final int wait;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        width: JcfSpacing.minTap,
        height: JcfSpacing.minTap,
        child: Center(
          child: Material(
            key: const ValueKey('live-chat-send'),
            color: wait > 0 ? JcfColors.sky300 : JcfColors.blue600,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: SizedBox(
                width: 44,
                height: 44,
                child: Center(
                  child: wait > 0
                      ? Text(
                          '${wait}s',
                          textScaler: TextScaler.noScaling,
                          style: JcfText.small.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        )
                      : const Icon(
                          Icons.send_rounded,
                          size: 20,
                          color: Colors.white,
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Avatar colours for chat participants: a small palette, chosen by the
/// name so a person keeps the same colour through a session.
const _avatarTones = [
  JcfTone.blue,
  JcfTone.green,
  JcfTone.purple,
  JcfTone.orange,
];

JcfTone avatarToneFor(String name) {
  var hash = 0;
  for (final unit in name.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return _avatarTones[hash % _avatarTones.length];
}

class _MessageTile extends StatelessWidget {
  const _MessageTile({
    required this.message,
    required this.onCopy,
    required this.onReport,
    required this.onBlock,
  });

  final LiveChatMessage message;
  final VoidCallback onCopy;
  final VoidCallback onReport;
  final VoidCallback onBlock;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final isStaff =
        message.role == 'moderator' || message.role == 'facilitator';
    final tone = avatarToneFor(message.displayName);

    if (message.deleted) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          '— ${t.messageReported}',
          style: JcfText.meta.copyWith(fontStyle: FontStyle.italic),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Opacity(
        opacity: message.pending ? 0.6 : 1,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isStaff ? JcfColors.blue600 : tone.surface,
                shape: BoxShape.circle,
              ),
              child: Text(
                message.displayName.isEmpty
                    ? '·'
                    : message.displayName.characters.first.toUpperCase(),
                style: JcfText.small.copyWith(
                  fontWeight: FontWeight.w800,
                  color: isStaff ? Colors.white : tone.ink,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        message.displayName,
                        style: JcfText.small.copyWith(
                          fontWeight: FontWeight.w700,
                          color: JcfColors.ink900,
                        ),
                      ),
                      if (isStaff)
                        Text(
                          message.role.toUpperCase(),
                          style: JcfText.eyebrow.copyWith(
                            fontSize: 9,
                            letterSpacing: 1,
                          ),
                        ),
                      Text(
                        DateFormat.jm(locale).format(message.createdAt),
                        style: JcfText.meta,
                      ),
                      if (message.failed)
                        const Icon(
                          Icons.error_outline_rounded,
                          size: 13,
                          color: JcfColors.rose,
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message.text,
                    style: JcfText.small.copyWith(color: JcfColors.ink700),
                  ),
                ],
              ),
            ),
            if (!message.pending)
              PopupMenuButton<String>(
                tooltip: t.reportMessage,
                icon: const Icon(
                  Icons.more_horiz_rounded,
                  size: 18,
                  color: JcfColors.ink400,
                ),
                onSelected: (value) => switch (value) {
                  'copy' => onCopy(),
                  'report' => onReport(),
                  _ => onBlock(),
                },
                itemBuilder: (context) => [
                  PopupMenuItem(value: 'copy', child: Text(t.liveChatCopy)),
                  if (message.contactId != null)
                    PopupMenuItem(
                      value: 'block',
                      child: Text(t.liveChatHideFrom(message.displayName)),
                    ),
                  PopupMenuItem(value: 'report', child: Text(t.reportMessage)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, this.showSignIn = false});

  final String text;
  final bool showSignIn;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.forum_outlined, size: 30, color: JcfColors.ink400),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center, style: JcfText.small),
            if (showSignIn) ...[
              const SizedBox(height: 12),
              JcfButton(
                label: t.signIn,
                size: JcfButtonSize.small,
                expand: false,
                onPressed: () => context.push('/login'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
