import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../events/event_reminders.dart' show eventClockProvider;
import 'consultation_models.dart';
import 'consultation_reminders.dart';
import 'consultation_widgets.dart';

// ---------------------------------------------------------------------------
// 11.1 Consultations home
// ---------------------------------------------------------------------------

/// Quiet and private: the next consultation if there is one, Book, My
/// consultations and How it works. No counts, no social proof.
class ConsultationsHomeScreen extends ConsumerWidget {
  const ConsultationsHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) {
      return ConsultSignInFirst(
        title: t.consultHomeTitle,
        message: t.consultSignInTitle,
        body: t.consultSignInBody,
      );
    }
    final async = ref.watch(consultationListProvider(false));
    final now = ref.watch(eventClockProvider)();
    ref.listen(consultationListProvider(false), (_, next) {
      // A refresh carries the old value while loading: wait for the new.
      if (next.isLoading) return;
      final list = next.asData?.value;
      if (list != null) ref.read(consultationReminderSyncProvider)(t, list);
    });
    final next = async.asData?.value
        .where((c) => c.status != ConsultationStatus.cancelled)
        .firstOrNull;
    return SessionScaffold(
      title: t.consultHomeTitle,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(consultationListProvider(false)),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          children: [
            Text(t.consultHomeIntro, style: JcfText.body),
            const SizedBox(height: 16),
            if (next != null) ...[
              Text(t.consultNextEyebrow.toUpperCase(), style: JcfText.eyebrow),
              const SizedBox(height: 8),
              _NextCard(consultation: next, now: now),
              const SizedBox(height: 16),
            ] else if (async.hasError) ...[
              JcfNote(
                icon: Icons.wifi_off_rounded,
                child: Text(t.consultLoadError, style: JcfText.small),
              ),
              const SizedBox(height: 16),
            ],
            JcfButton(
              key: const ValueKey('consult-book'),
              label: t.consultBook,
              icon: Icons.add_rounded,
              onPressed: () => context.push('/consultations/book'),
            ),
            const SizedBox(height: 12),
            JcfCard(
              flat: true,
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  JcfListRow(
                    leading: const JcfIconTile(
                      icon: Icons.event_note_rounded,
                      size: 40,
                    ),
                    title: t.consultMine,
                    showChevron: true,
                    onTap: () => context.push('/consultations/mine'),
                  ),
                  const Divider(height: 1, color: JcfColors.line),
                  JcfListRow(
                    leading: const JcfIconTile(
                      icon: Icons.info_outline_rounded,
                      size: 40,
                      tone: JcfTone.purple,
                    ),
                    title: t.consultHowItWorks,
                    showChevron: true,
                    onTap: () => context.push('/consultations/info'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NextCard extends StatelessWidget {
  const _NextCard({required this.consultation, required this.now});

  final Consultation consultation;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final c = consultation;
    final when = c.startsAt ?? c.date;
    final (status, tone) = consultStatusBadge(t, c);
    return Semantics(
      container: true,
      child: Material(
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/consultations/${c.id}'),
          child: Ink(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [JcfColors.cosmic900, JcfColors.cosmic600],
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SessionDateTile(when: when),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.startsAt == null
                            ? DateFormat.yMMMMEEEEd(locale).format(when)
                            : '${DateFormat.EEEE(locale).format(when)} · '
                                  '${DateFormat.jm(locale).format(when)}',
                        style: JcfText.title.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [
                          consultModeLine(t, c),
                          t.qaMinutes(c.durationMinutes),
                        ].join(' · '),
                        style: JcfText.small.copyWith(
                          color: const Color(0xFFDCE6FF),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          JcfBadge(label: status, tone: tone),
                          Text(
                            '${t.consultView} ›',
                            style: JcfText.small.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 11.2 Consultation information
// ---------------------------------------------------------------------------

class ConsultationInfoScreen extends ConsumerWidget {
  const ConsultationInfoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final loggedIn = ref.watch(isLoggedInProvider);
    final options = loggedIn
        ? ref.watch(consultationOptionsProvider).asData?.value
        : null;
    final minutes = options?.slotMinutes ?? 30;
    final days = options?.confirmDays ?? 2;
    final hours = options?.changeCutoffHours ?? 24;
    final rows = [
      (
        Icons.schedule_rounded,
        t.consultInfoLength(minutes),
        t.consultInfoLengthBody,
      ),
      (Icons.place_rounded, t.consultInfoWhere, t.consultInfoWhereBody),
      (
        Icons.verified_rounded,
        t.consultInfoConfirm,
        t.consultInfoConfirmBody(days),
      ),
      (
        Icons.edit_calendar_rounded,
        t.consultInfoChange,
        t.consultInfoChangeBody(hours),
      ),
    ];
    return SessionScaffold(
      title: t.consultInfoTitle,
      bottom: BottomAction(
        child: JcfButton(
          label: t.consultBook,
          onPressed: () => loggedIn
              ? context.push('/consultations/book')
              : context.push('/login'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Text(t.consultInfoIntro, style: JcfText.body),
          const SizedBox(height: 16),
          for (final (icon, title, body) in rows) ...[
            JcfCard(
              flat: true,
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  JcfIconTile(icon: icon, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: JcfText.title.copyWith(fontSize: 15),
                        ),
                        const SizedBox(height: 2),
                        Text(body, style: JcfText.small),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 6),
          JcfNote(
            icon: Icons.lock_outline_rounded,
            child: Text(t.consultPrivacyNote, style: JcfText.small),
          ),
        ],
      ),
    );
  }
}
