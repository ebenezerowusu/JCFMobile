import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../events/event_reminders.dart' show eventClockProvider;
import '../events/event_services.dart';
import 'attendance_screen.dart';
import 'leaving_sheet.dart';
import 'session_models.dart';
import 'session_widgets.dart';

/// Join an online meeting (design 10.10): a pre-join checklist, the
/// meeting ID and passcode for people who may attend (only inside the
/// window — the server hands them over, never earlier), and Join, which
/// asks once before leaving the app (10.11). Coming back afterwards opens
/// the attendance confirmation (10.12). A JCF Live session goes to the
/// player instead (10.9).
class JoinMeetingScreen extends ConsumerStatefulWidget {
  const JoinMeetingScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  ConsumerState<JoinMeetingScreen> createState() => _JoinMeetingScreenState();
}

class _JoinMeetingScreenState extends ConsumerState<JoinMeetingScreen>
    with WidgetsBindingObserver {
  JoinTicket? _ticket;
  String? _refused;
  bool _fetching = false;
  bool _opening = false;
  DateTime? _openedAt;
  bool _awaitingReturn = false;
  bool _redirected = false;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // The window opening, and the countdown, are read from the clock.
    _tick = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tick?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) onReturnedToApp();
  }

  /// Back from the meeting app: the attendance page (10.12).
  @visibleForTesting
  void onReturnedToApp() {
    if (!_awaitingReturn || !mounted) return;
    _awaitingReturn = false;
    final now = ref.read(eventClockProvider)();
    context.pushReplacement(
      '/sessions/${widget.sessionId}/attendance',
      extra: AttendanceArgs(openedAt: _openedAt, returnedAt: now),
    );
  }

  Future<void> _fetchTicket() async {
    if (_fetching || _ticket != null || _refused != null) return;
    _fetching = true;
    try {
      final ticket = await ref
          .read(sessionsRepositoryProvider)
          .join(widget.sessionId);
      if (!mounted) return;
      if (ticket.inApp) {
        if (!_redirected) {
          _redirected = true;
          context.pushReplacement('/live/${widget.sessionId}?tab=questions');
        }
        return;
      }
      setState(() => _ticket = ticket);
    } on JoinRefused catch (e) {
      // Too early by the server's clock: try again on the next tick.
      if (mounted && e.reason != 'not_open_yet') {
        setState(() => _refused = e.reason);
      }
    } catch (_) {
      // Offline: the Join button retries.
    } finally {
      _fetching = false;
    }
  }

  Future<void> _copy(String text, String done) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: text));
    messenger.showSnackBar(SnackBar(content: Text(done)));
  }

  Future<void> _join() async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    var ticket = _ticket;
    if (ticket == null) {
      await _fetchTicket();
      ticket = _ticket;
      if (ticket == null) {
        if (_refused == null) {
          messenger.showSnackBar(SnackBar(content: Text(t.genericError)));
        }
        return;
      }
    }
    if (!mounted) return;
    final copied = ticket.passcode.isNotEmpty;
    if (copied) {
      // Not awaited: the sheet should not wait on the clipboard.
      unawaited(
        Clipboard.setData(
          ClipboardData(text: ticket.passcode),
        ).catchError((Object _) {}),
      );
    }
    if (!mounted) return;
    final go = await LeavingSheet.confirm(
      context,
      ref,
      ticket.platform,
      passcodeCopied: copied,
    );
    if (!go || !mounted) return;
    setState(() => _opening = true);
    try {
      // Noted for attendance; not worth stopping the reader for.
      unawaited(
        ref
            .read(sessionsRepositoryProvider)
            .join(widget.sessionId, opening: true)
            .then<void>((_) {}, onError: (_) {}),
      );
      final opened = await ref.read(eventLinkOpenerProvider).open(ticket.url);
      if (!mounted) return;
      if (opened) {
        _openedAt = ref.read(eventClockProvider)();
        _awaitingReturn = true;
      } else {
        messenger.showSnackBar(
          SnackBar(
            content: Text(t.qaCouldNotOpen(platformName(t, ticket.platform))),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(sessionDetailProvider(widget.sessionId));
    final s = async.asData?.value;
    if (s == null) {
      return SessionScaffold(
        title: t.qaJoinTitle,
        background: JcfColors.white,
        body: Center(
          child: async.hasError
              ? SessionMessage(
                  icon: Icons.wifi_off_rounded,
                  title: t.qaLoadError,
                  actionLabel: t.learnRetryLoad,
                  onAction: () =>
                      ref.invalidate(sessionDetailProvider(widget.sessionId)),
                )
              : const CircularProgressIndicator(),
        ),
      );
    }

    final now = ref.read(eventClockProvider)();
    final locale = localeOf(context);
    final open = s.join.openAt(now) && !s.cancelled;
    final reason =
        _refused ??
        (s.join.allowed ||
                s.join.reason == 'not_open_yet' ||
                s.join.reason == 'ended'
            ? null
            : s.join.reason);
    if (s.inApp && open && reason == null && !_redirected) {
      // A JCF Live session joins in the player (10.9).
      _redirected = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.pushReplacement('/live/${s.id}?tab=questions');
      });
    } else if (open && reason == null && !s.inApp) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _fetchTicket());
    }
    final name = s.platform.label.isEmpty ? t.qaTheMeeting : s.platform.label;
    final ticket = _ticket;
    final until = s.startsAt.difference(now);
    final eyebrow = s.endedAt(now)
        ? t.qaSessionEnded
        : until.isNegative
        ? t.qaOnNow
        : until.inMinutes < 60
        ? t.qaStartsInMinutes((until.inSeconds / 60).ceil())
        : sessionDayTime(locale, s.startsAt);

    return SessionScaffold(
      title: s.title,
      background: JcfColors.white,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [JcfColors.cosmic900, JcfColors.cosmic600],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    eyebrow.toUpperCase(),
                    style: JcfText.eyebrow.copyWith(color: JcfColors.sky300),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  s.title,
                  style: JcfText.h3.copyWith(color: Colors.white, fontSize: 20),
                ),
                const SizedBox(height: 4),
                Text(
                  '${DateFormat.MMMEd(locale).format(s.startsAt)} · '
                  '${DateFormat.jm(locale).format(s.startsAt)} – '
                  '${DateFormat.jm(locale).format(s.endsAt)} · '
                  '${t.qaOnPlatform(name)}',
                  style: JcfText.small.copyWith(color: const Color(0xFFDCE6FF)),
                ),
                const SizedBox(height: 12),
                if (reason != null)
                  _RefusedNote(reason: reason, session: s)
                else if (open)
                  JcfButton(
                    key: const ValueKey('join-open'),
                    label: t.qaJoinOnPlatform(name),
                    variant: JcfButtonVariant.white,
                    trailingIcon: Icons.open_in_new_rounded,
                    loading: _opening,
                    onPressed: _opening ? null : _join,
                  )
                else
                  JcfButton(
                    key: const ValueKey('join-closed'),
                    label: s.endedAt(now)
                        ? t.qaSessionEnded
                        : t.qaJoinOpensAt(
                            DateFormat.jm(locale).format(s.join.opensAt),
                          ),
                    variant: JcfButtonVariant.white,
                    onPressed: null,
                  ),
              ],
            ),
          ),
          if (ticket != null &&
              (ticket.meetingId.isNotEmpty || ticket.passcode.isNotEmpty)) ...[
            const SizedBox(height: 16),
            Text(
              t.qaIfPlatformAsks(name).toUpperCase(),
              style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
            ),
            const SizedBox(height: 8),
            JcfCard(
              flat: true,
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  if (ticket.meetingId.isNotEmpty)
                    _CopyRow(
                      label: t.qaMeetingId,
                      value: ticket.meetingId,
                      copyLabel: t.qaCopyMeetingId,
                      onCopy: () => _copy(ticket.meetingId, t.qaCopied),
                    ),
                  if (ticket.meetingId.isNotEmpty && ticket.passcode.isNotEmpty)
                    const Divider(height: 1, color: JcfColors.line),
                  if (ticket.passcode.isNotEmpty)
                    _CopyRow(
                      label: t.qaPasscode,
                      value: ticket.passcode,
                      copyLabel: t.qaCopyPasscode,
                      onCopy: () => _copy(ticket.passcode, t.qaCopied),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            t.qaBeforeYouJoin.toUpperCase(),
            style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
          ),
          const SizedBox(height: 8),
          JcfNote(
            icon: Icons.checklist_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.qaChecklistName(name)),
                const SizedBox(height: 6),
                Text(t.qaChecklistQuiet),
                const SizedBox(height: 6),
                Text(t.qaChecklistNoApp(name)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: 18,
                color: JcfColors.ink500,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(t.qaDontShare, style: JcfText.meta)),
            ],
          ),
        ],
      ),
    );
  }
}

class _CopyRow extends StatelessWidget {
  const _CopyRow({
    required this.label,
    required this.value,
    required this.copyLabel,
    required this.onCopy,
  });

  final String label;
  final String value;
  final String copyLabel;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: JcfText.meta),
                SelectableText(
                  value,
                  style: JcfText.body.copyWith(
                    color: JcfColors.ink900,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),
          Semantics(
            label: copyLabel,
            button: true,
            excludeSemantics: true,
            child: JcfButton(
              label: t.qaCopy,
              icon: Icons.copy_rounded,
              size: JcfButtonSize.small,
              variant: JcfButtonVariant.soft,
              expand: false,
              onPressed: onCopy,
            ),
          ),
        ],
      ),
    );
  }
}

/// Why the reader cannot join, and what to do about it.
class _RefusedNote extends StatelessWidget {
  const _RefusedNote({required this.reason, required this.session});

  final String reason;
  final OnlineSession session;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final (text, action, route) = switch (reason) {
      'sign_in' => (t.qaJoinNeedsSignIn, t.signIn, '/login'),
      'register' => (
        t.qaJoinNeedsRegistration,
        t.qaSeeEvent,
        '/activities/${session.id}',
      ),
      'cancelled' => (t.qaJoinCancelled, null, null),
      'no_link' => (t.qaJoinNoLink, null, null),
      'ended' => (t.qaSessionEnded, null, null),
      _ => (t.qaJoinNotAllowed, null, null),
    };
    return Container(
      key: const ValueKey('join-refused'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0x26FFFFFF),
        borderRadius: BorderRadius.circular(JcfRadii.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: JcfText.small.copyWith(color: Colors.white)),
          if (action != null && route != null) ...[
            const SizedBox(height: 8),
            JcfButton(
              label: action,
              size: JcfButtonSize.small,
              variant: JcfButtonVariant.white,
              expand: false,
              onPressed: () => context.push(route),
            ),
          ],
        ],
      ),
    );
  }
}
