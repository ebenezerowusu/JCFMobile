import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/device_calendar.dart';
import '../../core/remote_image.dart' show RemoteImage;
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../events/event_reminders.dart';
import 'rsvp_sheet.dart';
import 'session_models.dart';
import 'session_widgets.dart';

/// The route that joins [s]: the live player with its Questions tab for a
/// JCF Live session (10.9), the meeting page otherwise (10.10).
String joinRoute(OnlineSession s) =>
    s.inApp ? '/live/${s.id}?tab=questions' : '/sessions/${s.id}/join';

/// Session detail (design 10.2): what, when, where and who, the questions
/// so far, and from here RSVP, Ask, Join, Reminders, Add to calendar, the
/// attendance question afterwards (10.12) and the recording (10.13).
class SessionDetailScreen extends ConsumerStatefulWidget {
  const SessionDetailScreen({super.key, required this.sessionId});

  final int sessionId;

  @override
  ConsumerState<SessionDetailScreen> createState() =>
      _SessionDetailScreenState();
}

class _SessionDetailScreenState extends ConsumerState<SessionDetailScreen> {
  /// Re-reads the clock so Join lights up when the window opens.
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  void _reload() => ref.invalidate(sessionDetailProvider(widget.sessionId));

  bool _requireSignIn() {
    if (ref.read(isLoggedInProvider)) return true;
    final t = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t.qaSignInToTakePart),
        action: SnackBarAction(
          label: t.signIn,
          onPressed: () => context.push('/login'),
        ),
      ),
    );
    return false;
  }

  Future<void> _rsvp(OnlineSession s) async {
    if (!_requireSignIn()) return;
    final updated = await RsvpSheet.show(context, s);
    if (updated != null && mounted) _reload();
  }

  Future<void> _ask(OnlineSession s) async {
    if (!_requireSignIn()) return;
    final sent = await context.push<bool>('/sessions/${s.id}/ask');
    if (sent == true && mounted) _reload();
  }

  Future<void> _addToCalendar(OnlineSession s) async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ref
        .read(calendarAdderProvider)
        .add(sessionCalendarEntry(s, sessionWhereLine(t, s)));
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(t.qaCalendarFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(sessionDetailProvider(widget.sessionId));
    final s = async.asData?.value;
    if (s == null) {
      return SessionScaffold(
        title: t.qaSessionTitle,
        body: Center(
          child: async.hasError
              ? SessionMessage(
                  icon: async.error is SessionNotFound
                      ? Icons.search_off_rounded
                      : Icons.wifi_off_rounded,
                  title: async.error is SessionNotFound
                      ? t.qaSessionNotFound
                      : t.qaLoadError,
                  actionLabel: async.error is SessionNotFound
                      ? null
                      : t.learnRetryLoad,
                  onAction: _reload,
                )
              : const CircularProgressIndicator(),
        ),
      );
    }

    final now = ref.read(eventClockProvider)();
    final locale = localeOf(context);
    final ended = s.endedAt(now);
    final reminders = ref.watch(eventRemindersProvider);
    final (audience, audienceTone) = audienceBadge(t, s.audience);
    final canJoin = !s.cancelled && s.join.canJoinAt(now);

    final footer = ended || s.cancelled
        ? null
        : SafeArea(
            top: false,
            child: Container(
              decoration: const BoxDecoration(
                color: JcfColors.white,
                border: Border(top: BorderSide(color: JcfColors.line)),
              ),
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              // Unbounded height so the buttons keep their own size.
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: canJoin
                            ? JcfButton(
                                key: const ValueKey('session-join'),
                                label: t.qaJoinNow,
                                icon: Icons.videocam_rounded,
                                onPressed: () => context.push(joinRoute(s)),
                              )
                            : JcfButton(
                                key: const ValueKey('session-rsvp'),
                                label: s.rsvp == null
                                    ? t.qaIllAttend
                                    : rsvpLabel(t, s.rsvp!),
                                icon: s.rsvp == RsvpStatus.going
                                    ? Icons.check_rounded
                                    : null,
                                variant: s.rsvp == null
                                    ? JcfButtonVariant.primary
                                    : JcfButtonVariant.soft,
                                onPressed: () => _rsvp(s),
                              ),
                      ),
                      if (s.questionsOpen) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: JcfButton(
                            key: const ValueKey('session-ask'),
                            label: t.qaAskAQuestion,
                            variant: JcfButtonVariant.outline,
                            onPressed: () => _ask(s),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          );

    return Scaffold(
      backgroundColor: JcfColors.white,
      bottomNavigationBar: footer,
      body: RefreshIndicator(
        onRefresh: () async => _reload(),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _Hero(session: s)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              sliver: SliverList.list(
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      JcfBadge(
                        label: sessionTypeLabel(t, s.type),
                        tone: sessionTypeTone(s.type),
                      ),
                      JcfBadge(label: audience, tone: audienceTone),
                      if (s.cancelled)
                        JcfBadge(label: t.qaCancelled, tone: JcfTone.rose),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Semantics(
                    header: true,
                    child: Text(s.title, style: JcfText.h2),
                  ),
                  const SizedBox(height: 12),
                  _Fact(
                    icon: Icons.calendar_month_rounded,
                    text: sessionLongWhen(locale, s),
                  ),
                  _Fact(
                    icon: Icons.videocam_rounded,
                    text: sessionWhereLine(t, s),
                  ),
                  if (s.hostName.isNotEmpty)
                    _Fact(
                      icon: Icons.person_rounded,
                      text: s.hostRole.isEmpty
                          ? t.qaHostedBy(s.hostName)
                          : t.qaHostedByRole(s.hostName, s.hostRole),
                    ),
                  if (s.rescheduledNote.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    JcfNote(
                      tone: JcfTone.orange,
                      icon: Icons.info_outline_rounded,
                      child: Text(s.rescheduledNote),
                    ),
                  ],
                  if (s.asksAttendance(now)) ...[
                    const SizedBox(height: 14),
                    _AttendancePrompt(session: s),
                  ],
                  if (s.recording.available) ...[
                    const SizedBox(height: 14),
                    JcfCard(
                      flat: true,
                      padding: EdgeInsets.zero,
                      child: JcfListRow(
                        leading: const JcfIconTile(
                          icon: Icons.play_circle_rounded,
                          tone: JcfTone.purple,
                          size: 40,
                        ),
                        title: t.qaWatchRecording,
                        subtitle: s.recording.durationSeconds == null
                            ? null
                            : clockStamp(
                                Duration(seconds: s.recording.durationSeconds!),
                              ),
                        showChevron: true,
                        onTap: () =>
                            context.push('/sessions/${s.id}/recording'),
                      ),
                    ),
                  ],
                  if (s.questionsEnabled) ...[
                    const SizedBox(height: 14),
                    _QuestionsCard(session: s),
                  ],
                  if (s.description.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(s.description, style: JcfText.body),
                  ],
                  if (!ended && !s.cancelled) ...[
                    const SizedBox(height: 12),
                    Text(
                      canJoin
                          ? t.qaJoinOpenNow
                          : t.qaJoinOpensAt(
                              DateFormat.jm(locale).format(s.join.opensAt),
                            ),
                      style: JcfText.small,
                    ),
                    const SizedBox(height: 14),
                    JcfCard(
                      flat: true,
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          JcfListRow(
                            leading: const JcfIconTile(
                              icon: Icons.notifications_rounded,
                              tone: JcfTone.purple,
                              size: 40,
                            ),
                            title: t.qaRemindersTitle,
                            subtitle: reminders.isOn('${s.id}')
                                ? t.qaRemindersOn
                                : t.qaRemindersOff,
                            showChevron: true,
                            onTap: () =>
                                context.push('/sessions/${s.id}/reminders'),
                          ),
                          const Divider(height: 1, color: JcfColors.line),
                          JcfListRow(
                            leading: const JcfIconTile(
                              icon: Icons.event_available_rounded,
                              size: 40,
                            ),
                            title: t.qaAddToCalendar,
                            onTap: () => _addToCalendar(s),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.session});

  final OnlineSession session;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final top = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: 190 + top,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (session.imageUrl.isNotEmpty)
            RemoteImage(
              url: session.imageUrl,
              asset:
                  'assets/images/live_now_player/live_now_player_stream_poster.webp',
              width: double.infinity,
              height: 190 + top,
            )
          else
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [JcfColors.cosmic900, JcfColors.cosmic600],
                ),
              ),
            ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.center,
                colors: [Color(0x59060E4A), Color(0x00060E4A)],
              ),
            ),
          ),
          PositionedDirectional(
            top: top + 8,
            start: 12,
            child: JcfIconButton(
              icon: Icons.arrow_back_rounded,
              tooltip: t.back,
              onDark: true,
              onPressed: () =>
                  context.canPop() ? context.pop() : context.go('/sessions'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: JcfColors.blue600),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: JcfText.small.copyWith(color: JcfColors.ink700),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Questions are open · 46 asked · Most upvoted: … · See questions".
class _QuestionsCard extends StatelessWidget {
  const _QuestionsCard({required this.session});

  final OnlineSession session;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final s = session;
    return Material(
      color: JcfColors.sky50,
      borderRadius: BorderRadius.circular(JcfRadii.md),
      child: InkWell(
        key: const ValueKey('session-questions'),
        borderRadius: BorderRadius.circular(JcfRadii.md),
        onTap: () => context.push('/sessions/${s.id}/questions'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      s.questionsOpen
                          ? t.qaQuestionsAreOpen
                          : t.qaQuestionsClosed,
                      style: JcfText.h3.copyWith(fontSize: 15),
                    ),
                  ),
                  Text(
                    t.qaAskedCount(s.questionCount),
                    style: JcfText.small.copyWith(
                      color: JcfColors.blue700,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              if (s.topQuestion.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  t.qaMostUpvoted(s.topQuestion),
                  style: JcfText.small.copyWith(color: const Color(0xFF1E2F66)),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                t.qaSeeQuestions,
                style: JcfText.link.copyWith(fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Did you attend?" once an outside meeting is over (10.12, D-19).
class _AttendancePrompt extends StatelessWidget {
  const _AttendancePrompt({required this.session});

  final OnlineSession session;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return JcfCard(
      key: const ValueKey('session-attendance-prompt'),
      flat: true,
      color: JcfColors.sky50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.qaDidYouAttend, style: JcfText.h3.copyWith(fontSize: 16)),
          const SizedBox(height: 4),
          Text(t.qaDidYouAttendBody, style: JcfText.small),
          const SizedBox(height: 10),
          JcfButton(
            label: t.qaConfirmAttendance,
            size: JcfButtonSize.small,
            onPressed: () => context.push('/sessions/${session.id}/attendance'),
          ),
        ],
      ),
    );
  }
}
