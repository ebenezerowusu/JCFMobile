import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../consultations/consultation_widgets.dart';
import '../events/event_reminders.dart' show eventClockProvider;
import 'volunteer_models.dart';
import 'volunteer_widgets.dart';

// ---------------------------------------------------------------------------
// 16.8 Log service hours
// ---------------------------------------------------------------------------

class VolLogHoursScreen extends ConsumerStatefulWidget {
  const VolLogHoursScreen({super.key});

  @override
  ConsumerState<VolLogHoursScreen> createState() => _VolLogHoursScreenState();
}

class _VolLogHoursScreenState extends ConsumerState<VolLogHoursScreen> {
  final _title = TextEditingController();
  final _note = TextEditingController();
  DateTime? _date;
  double _hours = 1;
  bool _sending = false;
  bool _tried = false;

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  DateTime get _today {
    final now = ref.read(eventClockProvider)();
    return DateTime(now.year, now.month, now.day);
  }

  Future<void> _pickDate() async {
    final today = _today;
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? today,
      firstDate: today.subtract(const Duration(days: volLogWindowDays)),
      lastDate: today,
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _send() async {
    final t = AppLocalizations.of(context)!;
    setState(() => _tried = true);
    if (_title.text.trim().isEmpty) return;
    setState(() => _sending = true);
    try {
      await ref
          .read(volunteerRepositoryProvider)
          .logHours(
            title: _title.text,
            date: _date ?? _today,
            hours: _hours,
            note: _note.text,
          );
      ref.invalidate(volHoursProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t.volHoursSent)));
      context.pushReplacement('/volunteer/hours');
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(volRefusal(t, e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) return VolSignIn(title: t.volLogHours);
    final locale = localeOf(context);
    final date = _date ?? _today;
    return SessionScaffold(
      title: t.volLogHours,
      background: JcfColors.white,
      bottom: BottomAction(
        child: JcfButton(
          key: const ValueKey('hours-send'),
          label: t.volSendForConfirmation,
          loading: _sending,
          onPressed: _sending ? null : _send,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          JcfTextField(
            key: const ValueKey('hours-title'),
            label: t.volWhatDidYouDo,
            controller: _title,
            hint: t.volWhatHint,
            textInputAction: TextInputAction.next,
            errorText: _tried && _title.text.trim().isEmpty
                ? t.volWhatRequired
                : null,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 14),
          Text(t.volDate, style: JcfText.eyebrow),
          const SizedBox(height: 6),
          JcfButton(
            key: const ValueKey('hours-date'),
            label: DateFormat.MMMEd(locale).format(date),
            icon: Icons.calendar_month_rounded,
            variant: JcfButtonVariant.outline,
            onPressed: _pickDate,
          ),
          const SizedBox(height: 14),
          Text(t.volHoursLabel, style: JcfText.eyebrow),
          const SizedBox(height: 6),
          Row(
            children: [
              JcfIconButton(
                key: const ValueKey('hours-less'),
                icon: Icons.remove_rounded,
                tooltip: t.volFewerHours,
                onPressed: _hours <= volHoursStep
                    ? null
                    : () => setState(() => _hours -= volHoursStep),
              ),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    volHours(t, locale, _hours),
                    key: const ValueKey('hours-value'),
                    textAlign: TextAlign.center,
                    style: JcfText.h2,
                  ),
                ),
              ),
              JcfIconButton(
                key: const ValueKey('hours-more'),
                icon: Icons.add_rounded,
                tooltip: t.volMoreHours,
                onPressed: _hours >= volHoursMax
                    ? null
                    : () => setState(() => _hours += volHoursStep),
              ),
            ],
          ),
          const SizedBox(height: 14),
          JcfTextField(
            key: const ValueKey('hours-note'),
            label: t.volNoteOptional,
            controller: _note,
            hint: t.volNoteHint,
            maxLines: 3,
          ),
          const SizedBox(height: 14),
          JcfNote(
            icon: Icons.info_outline_rounded,
            child: Text(t.volHoursConfirmNote, style: JcfText.small),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 16.9 Service hours history
// ---------------------------------------------------------------------------

class VolHoursScreen extends ConsumerStatefulWidget {
  const VolHoursScreen({super.key});

  @override
  ConsumerState<VolHoursScreen> createState() => _VolHoursScreenState();
}

class _VolHoursScreenState extends ConsumerState<VolHoursScreen> {
  int? _year;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) {
      return VolSignIn(title: t.volHoursTitle);
    }
    final locale = localeOf(context);
    final async = ref.watch(volHoursProvider(_year));
    final data = async.asData?.value;
    return SessionScaffold(
      title: t.volHoursTitle,
      subtitle: data == null ? null : '${data.year}',
      bottom: BottomAction(
        child: JcfButton(
          key: const ValueKey('hours-log'),
          label: t.volLogHours,
          icon: Icons.add_rounded,
          variant: JcfButtonVariant.outline,
          onPressed: () => context.push('/volunteer/hours/log'),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(volHoursProvider(_year)),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            if (data == null)
              volLoadingOrError(
                t,
                async,
                () => ref.invalidate(volHoursProvider(_year)),
              )
            else ...[
              if (data.years.length > 1) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final y in data.years)
                      JcfChip(
                        key: ValueKey('year-$y'),
                        label: '$y',
                        selected: y == data.year,
                        onTap: () => setState(() => _year = y),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              JcfCard(
                key: const ValueKey('hours-summary'),
                color: JcfColors.sky50,
                flat: true,
                padding: const EdgeInsets.all(14),
                onTap: () =>
                    context.push('/volunteer/summary?year=${data.year}'),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.volYourService(data.year),
                            style: JcfText.meta,
                          ),
                          Text(
                            t.volHoursLong(volNumber(locale, data.total)),
                            key: const ValueKey('hours-total'),
                            style: JcfText.h3,
                          ),
                        ],
                      ),
                    ),
                    const ExcludeSemantics(
                      child: Icon(
                        Icons.chevron_right_rounded,
                        color: JcfColors.ink400,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (data.waiting.isNotEmpty) ...[
                _MonthHeader(
                  title: t.volWaitingForConfirmation,
                  total: volHours(t, locale, data.waitingTotal),
                ),
                for (final e in data.waiting) _HoursRow(entry: e),
                const SizedBox(height: 12),
              ],
              for (final m in data.months) ...[
                _MonthHeader(
                  title: DateFormat.MMMM(locale).format(m.month),
                  total: volHours(t, locale, m.total),
                ),
                for (final e in m.entries) _HoursRow(entry: e),
                const SizedBox(height: 12),
              ],
              if (data.entries.isEmpty)
                SessionMessage(
                  icon: Icons.schedule_rounded,
                  title: t.volNoHours,
                  body: t.volNoHoursBody,
                ),
              Text(
                t.volWaitingNotCounted,
                style: JcfText.meta,
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({required this.title, required this.total});

  final String title;
  final String total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            Expanded(child: Text(title.toUpperCase(), style: JcfText.eyebrow)),
            Text(total, style: JcfText.small),
          ],
        ),
      ),
    );
  }
}

class _HoursRow extends StatelessWidget {
  const _HoursRow({required this.entry});

  final HoursEntry entry;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final e = entry;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: JcfCard(
        key: ValueKey('hours-${e.id}'),
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.title, style: JcfText.title.copyWith(fontSize: 15)),
                  Text(
                    '${DateFormat.MMMEd(locale).format(e.date)} · '
                    '${e.source == HoursSource.shift ? t.volFromShift : t.volLoggedByYou}',
                    style: JcfText.meta,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(volHours(t, locale, e.hours), style: JcfText.title),
                const SizedBox(height: 2),
                e.confirmed
                    ? JcfBadge(label: t.volConfirmed, tone: JcfTone.green)
                    : JcfBadge(label: t.volWaiting, tone: JcfTone.orange),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 16.10 Volunteer summary — a thank-you, not a score
// ---------------------------------------------------------------------------

class VolSummaryScreen extends ConsumerWidget {
  const VolSummaryScreen({super.key, this.year});

  final int? year;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) {
      return VolSignIn(title: t.volHoursTitle);
    }
    final locale = localeOf(context);
    final async = ref.watch(volHoursProvider(year));
    final data = async.asData?.value;
    const barColors = [Color(0xFF7FE0A8), Color(0xFF8FC1FF), Color(0xFFC9A8FF)];
    return Scaffold(
      backgroundColor: JcfColors.cosmic900,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [JcfColors.cosmic900, JcfColors.cosmic600],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 28),
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: JcfIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: t.back,
                  onDark: true,
                  onPressed: () => context.canPop()
                      ? context.pop()
                      : context.go('/volunteer/hours'),
                ),
              ),
              const SizedBox(height: 16),
              if (data == null)
                Theme(
                  data: Theme.of(context),
                  child: volLoadingOrError(
                    t,
                    async,
                    () => ref.invalidate(volHoursProvider(year)),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.volYourService(data.year).toUpperCase(),
                        style: JcfText.eyebrow.copyWith(
                          color: JcfColors.sky200,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Semantics(
                        header: true,
                        child: Text(
                          t.volHoursLong(volNumber(locale, data.total)),
                          key: const ValueKey('summary-total'),
                          style: JcfText.display.copyWith(
                            color: JcfColors.white,
                          ),
                        ),
                      ),
                      Text(
                        t.volAcross(
                          t.volDaysCount(data.days),
                          t.volPlacesCount(data.places),
                        ),
                        style: JcfText.body.copyWith(color: JcfColors.sky200),
                      ),
                      const SizedBox(height: 20),
                      for (final (i, (area, hours)) in data.areas.indexed) ...[
                        Semantics(
                          container: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      area,
                                      style: JcfText.small.copyWith(
                                        color: JcfColors.white,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    volHours(t, locale, hours),
                                    style: JcfText.small.copyWith(
                                      color: JcfColors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              ExcludeSemantics(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: data.total == 0
                                        ? 0
                                        : hours / data.total,
                                    minHeight: 8,
                                    backgroundColor: const Color(0x26FFFFFF),
                                    color: barColors[i % barColors.length],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0x1AFFFFFF),
                          borderRadius: BorderRadius.circular(JcfRadii.lg),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.volThankYouQuote,
                              style: JcfText.body.copyWith(
                                color: JcfColors.white,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              t.volTeam,
                              style: JcfText.meta.copyWith(
                                color: JcfColors.sky200,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
