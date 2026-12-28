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
// 11.8 Booking confirmation
// ---------------------------------------------------------------------------

/// "Request sent": clear that this is a request until the office confirms
/// it, and that the calendar comes after.
class ConsultationSentScreen extends ConsumerWidget {
  const ConsultationSentScreen({
    super.key,
    required this.consultationId,
    this.initial,
  });

  final String consultationId;
  final Consultation? initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final c =
        initial ??
        ref.watch(consultationDetailProvider(consultationId)).asData?.value;
    final days =
        ref.watch(consultationOptionsProvider).asData?.value.confirmDays ?? 2;
    return SessionScaffold(
      title: t.consultSentTitle,
      close: true,
      bottom: BottomAction(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            JcfButton(
              key: const ValueKey('sent-mine'),
              label: t.consultViewMine,
              onPressed: () => context.go('/consultations/mine'),
            ),
            const SizedBox(height: 4),
            JcfButton(
              label: t.consultBackHome,
              variant: JcfButtonVariant.ghost,
              onPressed: () => context.go('/home'),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const Center(
            child: JcfIconTile(
              icon: Icons.mark_email_read_rounded,
              size: 64,
              tone: JcfTone.green,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            t.consultSentTitle,
            style: JcfText.h2,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            t.consultSentBody(days),
            style: JcfText.body,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          if (c != null && c.startsAt != null)
            JcfCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SessionDateTile(when: c.startsAt!),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          consultDayTime(locale, c.startsAt!),
                          style: JcfText.title.copyWith(fontSize: 15),
                        ),
                        Text(consultModeLine(t, c), style: JcfText.meta),
                        const SizedBox(height: 6),
                        JcfBadge(
                          label: t.consultStatusWaiting,
                          tone: JcfTone.blue,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Text(
            t.consultCalendarLater,
            style: JcfText.meta,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 11.9 My consultations · 11.11 Past consultations
// ---------------------------------------------------------------------------

class MyConsultationsScreen extends ConsumerStatefulWidget {
  const MyConsultationsScreen({super.key, this.past = false});

  final bool past;

  @override
  ConsumerState<MyConsultationsScreen> createState() =>
      _MyConsultationsScreenState();
}

class _MyConsultationsScreenState extends ConsumerState<MyConsultationsScreen> {
  late bool _past = widget.past;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) {
      return ConsultSignInFirst(
        title: t.consultMine,
        message: t.consultSignInTitle,
        body: t.consultSignInBody,
      );
    }
    final async = ref.watch(consultationListProvider(_past));
    final now = ref.watch(eventClockProvider)();
    ref.listen(consultationListProvider(_past), (_, next) {
      // A refresh carries the old value while loading: wait for the new.
      if (next.isLoading) return;
      final list = next.asData?.value;
      if (list != null) ref.read(consultationReminderSyncProvider)(t, list);
    });
    final list = async.asData?.value;
    final lastCompleted = _past
        ? list
              ?.where((c) => c.status == ConsultationStatus.completed)
              .firstOrNull
        : null;
    return SessionScaffold(
      title: t.consultMine,
      bottom: BottomAction(
        child: JcfButton(
          label: t.consultBookAnother,
          icon: Icons.add_rounded,
          variant: JcfButtonVariant.outline,
          onPressed: () => context.push('/consultations/book'),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(consultationListProvider(_past)),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            JcfSegmented<bool>(
              segments: [(false, t.consultUpcoming), (true, t.consultPast)],
              selected: _past,
              onChanged: (v) => setState(() => _past = v),
            ),
            const SizedBox(height: 12),
            if (list == null)
              async.hasError
                  ? SessionMessage(
                      icon: Icons.wifi_off_rounded,
                      title: t.consultLoadError,
                      actionLabel: t.learnRetryLoad,
                      onAction: () =>
                          ref.invalidate(consultationListProvider(_past)),
                    )
                  : const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    )
            else if (list.isEmpty)
              SessionMessage(
                icon: Icons.event_available_rounded,
                title: _past ? t.consultNoPast : t.consultNoUpcoming,
              )
            else
              for (final c in list) ...[
                ConsultationRow(consultation: c, now: now),
                const SizedBox(height: 10),
              ],
            if (lastCompleted != null) ...[
              const SizedBox(height: 6),
              JcfCard(
                flat: true,
                color: JcfColors.sky50,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.consultFollowUpTitle, style: JcfText.title),
                    const SizedBox(height: 4),
                    Text(t.consultFollowUpBody, style: JcfText.small),
                    const SizedBox(height: 10),
                    JcfButton(
                      key: const ValueKey('consult-follow-up'),
                      label: t.consultBookFollowUp,
                      variant: JcfButtonVariant.soft,
                      onPressed: () => context.push(
                        '/consultations/book',
                        extra: lastCompleted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "15 Dec" style short date used in steps.
String consultStepDate(String locale, DateTime when) =>
    '${DateFormat.MMMEd(locale).format(when)}, ${DateFormat.jm(locale).format(when)}';
