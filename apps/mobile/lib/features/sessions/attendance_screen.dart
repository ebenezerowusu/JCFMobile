import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import 'session_models.dart';
import 'session_widgets.dart';

/// When the reader left for the meeting and came back (10.12).
@immutable
class AttendanceArgs {
  const AttendanceArgs({this.openedAt, this.returnedAt});

  final DateTime? openedAt;
  final DateTime? returnedAt;
}

enum _Stage { asking, saving, attended, notAttended, failed }

/// Attendance confirmation (design 10.12, D-19). Back from the meeting
/// app it records "attended" straight away and thanks the reader, with
/// "I didn't actually join" to take it back; opened later from the
/// session it asks "Did you attend?". The host's list, when marked, wins
/// and the page says so.
class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key, required this.sessionId, this.args});

  final String sessionId;

  /// Present when the reader has just come back from the meeting.
  final AttendanceArgs? args;

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  _Stage _stage = _Stage.asking;
  SessionAttendance? _result;
  String _feedback = '';

  @override
  void initState() {
    super.initState();
    if (widget.args != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _answer(true));
    }
  }

  Future<void> _answer(bool attended) async {
    setState(() => _stage = _Stage.saving);
    try {
      final result = await ref
          .read(sessionsRepositoryProvider)
          .confirmAttendance(
            widget.sessionId,
            attended: attended,
            openedAt: widget.args?.openedAt,
            returnedAt: widget.args?.returnedAt,
          );
      if (!mounted) return;
      ref.invalidate(sessionDetailProvider(widget.sessionId));
      setState(() {
        _result = result;
        _stage = (result.attended ?? attended)
            ? _Stage.attended
            : _Stage.notAttended;
      });
    } catch (_) {
      if (mounted) setState(() => _stage = _Stage.failed);
    }
  }

  Future<void> _sendFeedback(String value) async {
    setState(() => _feedback = value);
    try {
      await ref
          .read(sessionsRepositoryProvider)
          .confirmAttendance(widget.sessionId, feedback: value);
    } catch (_) {
      // A rating is a nicety; nothing to interrupt the reader for.
    }
  }

  void _done() => context.canPop()
      ? context.pop()
      : context.go('/sessions/${widget.sessionId}');

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final s = ref.watch(sessionDetailProvider(widget.sessionId)).asData?.value;
    final locale = localeOf(context);
    final when = s == null
        ? ''
        : '${sessionDayTime(locale, s.startsAt)} · '
              '${s.inApp || s.platform.label.isEmpty ? t.qaOnline : t.qaOnPlatform(s.platform.label)}';
    final hostWins = _result?.source == 'host';

    final Widget content;
    final List<Widget> actions;
    switch (_stage) {
      case _Stage.asking:
      case _Stage.saving:
        content = Column(
          children: [
            const JcfIconTile(icon: Icons.how_to_reg_rounded, size: 88),
            const SizedBox(height: 14),
            Semantics(
              header: true,
              child: Text(
                t.qaDidYouAttend,
                style: JcfText.h2,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
            if (s != null)
              Text(
                '${s.title}\n$when',
                style: JcfText.body,
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 12),
            JcfNote(child: Text(t.qaAttendanceExplain)),
          ],
        );
        actions = [
          JcfButton(
            key: const ValueKey('attendance-yes'),
            label: t.qaYesIAttended,
            loading: _stage == _Stage.saving,
            onPressed: _stage == _Stage.saving ? null : () => _answer(true),
          ),
          const SizedBox(height: 8),
          JcfButton(
            key: const ValueKey('attendance-no'),
            label: t.qaNoIDidnt,
            variant: JcfButtonVariant.ghost,
            onPressed: _stage == _Stage.saving ? null : () => _answer(false),
          ),
        ];
      case _Stage.attended:
        final args = widget.args;
        content = Column(
          key: const ValueKey('attendance-confirmed'),
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                color: JcfColors.green50,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 44,
                color: JcfColors.green,
              ),
            ),
            const SizedBox(height: 14),
            Semantics(
              header: true,
              liveRegion: true,
              child: Text(
                t.qaThanksForJoining,
                style: JcfText.h2,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
            if (s != null)
              Text(
                '${s.title}\n$when',
                style: JcfText.body,
                textAlign: TextAlign.center,
              ),
            if (args?.openedAt != null && args?.returnedAt != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _Stat(
                      label: t.qaYouOpenedIt,
                      value: DateFormat.jm(locale).format(args!.openedAt!),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Stat(
                      label: t.qaBackInApp,
                      value: DateFormat.jm(locale).format(args.returnedAt!),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            JcfNote(
              child: Text(
                hostWins ? t.qaAttendanceHostList : t.qaAttendanceRecorded,
              ),
            ),
            const SizedBox(height: 16),
            Text(t.qaHowWasIt, style: JcfText.h3.copyWith(fontSize: 15)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final (value, label) in [
                  ('helpful', t.qaFeedbackHelpful),
                  ('very_helpful', t.qaFeedbackVeryHelpful),
                  ('hard_to_follow', t.qaFeedbackHard),
                ])
                  JcfChip(
                    label: label,
                    selected: _feedback == value,
                    onTap: () => _sendFeedback(value),
                  ),
              ],
            ),
          ],
        );
        actions = [
          JcfButton(label: t.qaDone, onPressed: _done),
          if (!hostWins) ...[
            const SizedBox(height: 8),
            JcfButton(
              key: const ValueKey('attendance-undo'),
              label: t.qaDidntActuallyJoin,
              variant: JcfButtonVariant.ghost,
              onPressed: () => _answer(false),
            ),
          ],
        ];
      case _Stage.notAttended:
        content = Column(
          key: const ValueKey('attendance-not'),
          children: [
            const JcfIconTile(icon: Icons.event_busy_rounded, size: 88),
            const SizedBox(height: 14),
            Semantics(
              header: true,
              liveRegion: true,
              child: Text(
                t.qaNotCounted,
                style: JcfText.h2,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hostWins ? t.qaAttendanceHostList : t.qaNotCountedBody,
              style: JcfText.body,
              textAlign: TextAlign.center,
            ),
          ],
        );
        actions = [JcfButton(label: t.qaDone, onPressed: _done)];
      case _Stage.failed:
        content = SessionMessage(
          icon: Icons.wifi_off_rounded,
          title: t.qaAttendanceFailed,
        );
        actions = [
          JcfButton(
            label: t.learnRetryLoad,
            onPressed: () => setState(() => _stage = _Stage.asking),
          ),
        ];
    }

    return SessionScaffold(
      title: '',
      background: JcfColors.white,
      bottom: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(mainAxisSize: MainAxisSize.min, children: actions),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        children: [content],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: JcfColors.sky25,
        borderRadius: BorderRadius.circular(JcfRadii.md),
        border: Border.all(color: JcfColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: JcfText.meta),
          Text(value, style: JcfText.title),
        ],
      ),
    );
  }
}
