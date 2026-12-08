import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import 'program_discover_models.dart';
import 'registration_widgets.dart' show formatMoney;

/// Shared pieces of Programs discover (designs 7.1–7.6).

const programFallbackImage = 'assets/images/guest_find_programme.webp';
const programSearchRoute = '/programs/search';
const programFinderRoute = '/programs/find';
String programRoute(String slug) => '/programs/$slug';

/// A badge shows "n places left" from this many down (D-218).
const fewPlacesThreshold = 20;

String programTypeLabel(AppLocalizations t, String type) => switch (type) {
  'course' => t.progTypeCourse,
  'workshop' => t.progTypeWorkshop,
  'gathering' => t.progTypeGathering,
  _ => t.progTypeRetreat,
};

String programTypePlural(AppLocalizations t, String type) => switch (type) {
  'course' => t.progTypeCourses,
  'workshop' => t.progTypeWorkshops,
  'gathering' => t.progTypeGatherings,
  _ => t.progTypeRetreats,
};

(IconData, JcfTone) programTypeLook(String type) => switch (type) {
  'course' => (Icons.menu_book_rounded, JcfTone.blue),
  'workshop' => (Icons.groups_rounded, JcfTone.purple),
  'gathering' => (Icons.diversity_3_rounded, JcfTone.teal),
  _ => (Icons.landscape_rounded, JcfTone.orange),
};

(String, JcfTone) audienceBadge(AppLocalizations t, String audience) =>
    switch (audience) {
      'members' => (t.progAudienceMembers, JcfTone.purple),
      'students' => (t.progAudienceStudents, JcfTone.blue),
      _ => (t.progAudienceEveryone, JcfTone.green),
    };

String _locale(BuildContext context) =>
    Localizations.localeOf(context).toString();

DateTime? _day(String? iso) {
  if (iso == null || iso.isEmpty) return null;
  final d = DateTime.tryParse(iso);
  return d == null ? null : DateTime(d.year, d.month, d.day);
}

/// "6 Dec" in the reader's language.
String dayMonth(BuildContext context, DateTime date) =>
    DateFormat.MMMd(_locale(context)).format(date);

/// "Sat, Dec 6 – Sun, Dec 7", one day, or "Dates to come".
String programDateRange(BuildContext context, Program p) {
  final t = AppLocalizations.of(context)!;
  final start = _day(p.startsOn);
  final end = _day(p.endsOn);
  if (start == null) return t.progDatesToCome;
  final fmt = DateFormat.MMMEd(_locale(context));
  if (end == null || end == start) return fmt.format(start);
  return '${fmt.format(start)} – ${fmt.format(end)}';
}

/// "Online", or the centre's city, location or venue.
String programPlace(AppLocalizations t, Program p) =>
    p.isOnline && p.venue.isEmpty ? t.progOnline : p.place;

/// "Sat, Dec 6 – Sun, Dec 7 · Aburi".
String programMeta(BuildContext context, Program p) {
  final t = AppLocalizations.of(context)!;
  final place = programPlace(t, p);
  return [
    programDateRange(context, p),
    if (place.isNotEmpty) place,
  ].join(' · ');
}

/// "Free", "GHS 600.00" or "from GHS 950.00"; empty when the server did
/// not say.
String programPrice(BuildContext context, Program p) {
  final t = AppLocalizations.of(context)!;
  final price = p.fromPrice;
  if (price == null) return p.requiresPayment ? '' : t.progFree;
  if (price == 0) return t.progFree;
  final money = formatMoney(context, p.currency, price);
  return p.priceVaries ? t.progFromPrice(money) : money;
}

/// The state as a badge: label and tone.
(String, JcfTone) programStateBadge(BuildContext context, Program p) {
  final t = AppLocalizations.of(context)!;
  return switch (programStateOf(p)) {
    ProgramState.registered => (t.progStateRegistered, JcfTone.green),
    ProgramState.closed => (t.progStateClosed, JcfTone.rose),
    ProgramState.full => (t.progStateFull, JcfTone.rose),
    ProgramState.openingSoon =>
      p.registrationOpensAt == null
          ? (t.progStateOpeningSoon, JcfTone.blue)
          : (
              t.progStateOpensOn(dayMonth(context, p.registrationOpensAt!)),
              JcfTone.blue,
            ),
    ProgramState.open
        when p.placesLeft != null && p.placesLeft! <= fewPlacesThreshold =>
      (t.progStatePlacesLeft(p.placesLeft!), JcfTone.orange),
    ProgramState.open => (t.progStateOpen, JcfTone.green),
  };
}

class ProgramStateBadge extends StatelessWidget {
  const ProgramStateBadge({super.key, required this.program});

  final Program program;

  @override
  Widget build(BuildContext context) {
    final (label, tone) = programStateBadge(context, program);
    return JcfBadge(label: label, tone: tone);
  }
}

/// The programme's cover, or the packaged picture.
class ProgramCover extends StatelessWidget {
  const ProgramCover({
    super.key,
    required this.program,
    required this.height,
    this.width = double.infinity,
  });

  final Program program;
  final double height;
  final double width;

  @override
  Widget build(BuildContext context) => RemoteImage(
    url: program.imageUrl,
    asset: programFallbackImage,
    width: width,
    height: height,
  );
}

/// A full programme card (design 7.5): cover with the state, title,
/// dates and place, type and audience, price.
class ProgramCard extends StatelessWidget {
  const ProgramCard({super.key, required this.program});

  final Program program;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final p = program;
    final (stateLabel, _) = programStateBadge(context, p);
    final (audience, audienceTone) = audienceBadge(t, p.audience);
    final (_, typeTone) = programTypeLook(p.type);
    final price = programPrice(context, p);
    final meta = programMeta(context, p);
    return Semantics(
      button: true,
      label: [
        p.title,
        meta,
        programTypeLabel(t, p.type),
        audience,
        stateLabel,
        if (price.isNotEmpty) price,
      ].join('. '),
      excludeSemantics: true,
      child: JcfCard(
        key: ValueKey('program-card-${p.slug}'),
        padding: EdgeInsets.zero,
        onTap: () => context.push(programRoute(p.slug)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(JcfRadii.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  ProgramCover(program: p, height: 120),
                  PositionedDirectional(
                    top: 10,
                    start: 10,
                    end: 10,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: ProgramStateBadge(program: p),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.title, style: JcfText.title.copyWith(fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(meta, style: JcfText.meta),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        JcfBadge(
                          label: programTypeLabel(t, p.type),
                          tone: typeTone,
                        ),
                        JcfBadge(label: audience, tone: audienceTone),
                        if (p.isOnline)
                          JcfBadge(label: t.progOnline, tone: JcfTone.teal),
                      ],
                    ),
                    if (price.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          price,
                          key: ValueKey('program-price-${p.slug}'),
                          style: JcfText.title.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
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

/// A compact row (design 7.3, and Coming up on 7.1): thumbnail, title
/// (with the search match marked), meta, state and price.
class ProgramRow extends StatelessWidget {
  const ProgramRow({super.key, required this.program, this.title, this.onOpen});

  final Program program;

  /// Called before the programme opens (search remembers the term).
  final VoidCallback? onOpen;

  /// The title as shown, for a highlighted search match.
  final Widget? title;

  @override
  Widget build(BuildContext context) {
    final p = program;
    final (stateLabel, _) = programStateBadge(context, p);
    final price = programPrice(context, p);
    final meta = programMeta(context, p);
    return Semantics(
      button: true,
      label: [
        p.title,
        meta,
        stateLabel,
        if (price.isNotEmpty) price,
      ].join('. '),
      excludeSemantics: true,
      child: JcfCard(
        key: ValueKey('program-row-${p.slug}'),
        padding: const EdgeInsets.all(12),
        onTap: () {
          onOpen?.call();
          context.push(programRoute(p.slug));
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: ProgramCover(program: p, height: 76, width: 76),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  title ??
                      Text(
                        p.title,
                        style: JcfText.title.copyWith(fontSize: 15),
                      ),
                  const SizedBox(height: 3),
                  Text(meta, style: JcfText.meta),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ProgramStateBadge(program: p),
                      if (price.isNotEmpty)
                        Text(
                          price,
                          style: JcfText.small.copyWith(
                            fontWeight: FontWeight.w700,
                            color: JcfColors.ink900,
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
    );
  }
}

/// A text button with a 48-pixel target ("See all", "Cancel").
class ProgramTextLink extends StatelessWidget {
  const ProgramTextLink({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    label: label,
    excludeSemantics: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(JcfRadii.sm),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: JcfSpacing.minTap,
          minWidth: JcfSpacing.minTap,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              style: JcfText.link.copyWith(
                fontSize: 14,
                color: onTap == null ? JcfColors.ink400 : null,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The shared date-range picker of the finder and the filter sheet.
Future<DateTimeRange?> pickProgramDates(
  BuildContext context, {
  DateTime? from,
  DateTime? to,
}) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return showDateRangePicker(
    context: context,
    firstDate: today,
    lastDate: DateTime(today.year + 3, 12, 31),
    initialDateRange: from != null && to != null && !from.isBefore(today)
        ? DateTimeRange(start: from, end: to)
        : null,
  );
}

/// "6 Dec – 31 Mar 2027".
String dateRangeLabel(BuildContext context, DateTime from, DateTime to) {
  final locale = _locale(context);
  return '${DateFormat.MMMd(locale).format(from)} – '
      '${DateFormat.yMMMd(locale).format(to)}';
}
