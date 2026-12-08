import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../practice/practice_tracking_widgets.dart' show PracticeAsync;
import 'programs_repository.dart';
import 'registration_models.dart';
import 'registration_payment.dart';
import 'registration_services.dart';
import 'registration_widgets.dart';

/// Registration detail (design 7.28): status, dates and venue with
/// Directions, the people and their QR cards, rooms, what it cost and how
/// it was paid, the receipt, and cancelling by the programme's rule (D-12:
/// never a refund in the app).
class RegistrationDetailScreen extends ConsumerWidget {
  const RegistrationDetailScreen({super.key, required this.reference});

  final String reference;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final detail = ref.watch(registrationDetailProvider(reference));
    return RegistrationPage(
      eyebrow: reference,
      title: detail.asData?.value.program.title ?? t.regDetailTitle,
      body: RefreshIndicator(
        onRefresh: () async =>
            ref.invalidate(registrationDetailProvider(reference)),
        child: ListView(
          padding: registrationPagePadding(context),
          children: [
            PracticeAsync<RegistrationDetail>(
              value: detail,
              onRetry: () =>
                  ref.invalidate(registrationDetailProvider(reference)),
              builder: (d) => _DetailBody(detail: d),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailBody extends ConsumerStatefulWidget {
  const _DetailBody({required this.detail});

  final RegistrationDetail detail;

  @override
  ConsumerState<_DetailBody> createState() => _DetailBodyState();
}

class _DetailBodyState extends ConsumerState<_DetailBody> {
  bool _busy = false;

  RegistrationDetail get d => widget.detail;

  void _snack(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _directions() async {
    final t = AppLocalizations.of(context)!;
    final p = d.program;
    final opened = await ref
        .read(directionsLauncherProvider)
        .open(
          latitude: p.latitude,
          longitude: p.longitude,
          query: [
            p.venueName,
            p.venueAddress,
          ].where((s) => s.isNotEmpty).join(', '),
        );
    if (!opened && mounted) _snack(t.regDirectionsFailed);
  }

  Future<void> _cancel() async {
    final t = AppLocalizations.of(context)!;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.regCancelConfirmTitle),
        content: Text(
          d.isPaid ? t.regCancelConfirmPaid : t.regCancelConfirmBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(t.regKeepPlace),
          ),
          TextButton(
            key: const ValueKey('cancel-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: JcfColors.rose),
            child: Text(t.regCancelPlace),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(programsRepositoryProvider).cancel(d.reference);
      if (!mounted) return;
      _snack(t.regCancelled);
      refreshRegistrations(ref, d.reference);
    } catch (e) {
      if (!mounted) return;
      _snack(
        refusalCode(e) == 'contact_centre'
            ? t.regCancelContactCentre
            : t.regCancelFailed,
      );
      refreshRegistrations(ref, d.reference);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final (status, tone) = statusBadge(t, d);
    final when = programWhen(t, d.program);
    final p = d.program;
    final pending = d.holdActive(DateTime.now());
    final active =
        d.status == RegistrationStatus.confirmed ||
        d.status == RegistrationStatus.pending;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            JcfBadge(label: status, tone: tone),
            if (when != null && active) JcfBadge(label: when),
          ],
        ),
        const SizedBox(height: 12),

        // When and where.
        JcfCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (p.startsOn != null)
                _IconLine(
                  icon: Icons.event_rounded,
                  text: programDates(context, p),
                ),
              if (p.venueName.isNotEmpty || p.venueAddress.isNotEmpty) ...[
                const SizedBox(height: 8),
                _IconLine(
                  icon: Icons.place_rounded,
                  text: p.venueName.isNotEmpty ? p.venueName : p.venueAddress,
                  sub: p.venueName.isNotEmpty && p.venueAddress.isNotEmpty
                      ? p.venueAddress
                      : null,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Unpaid: held until, and finishing the payment.
        if (pending) ...[
          JcfNote(
            icon: Icons.schedule_rounded,
            tone: JcfTone.orange,
            child: Text(
              d.expiresAt == null
                  ? t.regPaymentNotFinished
                  : t.regHeldUntil(dayAndTime(context, d.expiresAt!)),
            ),
          ),
          const SizedBox(height: 10),
          // Resume paying while the places are held (7.17).
          JcfButton(
            key: const ValueKey('finish-paying'),
            label: t.regFinishPaying,
            icon: Icons.lock_rounded,
            onPressed: _busy
                ? null
                : () => context.push(registrationPayRoute(d.reference)),
          ),
          const SizedBox(height: 12),
        ],
        if (d.status == RegistrationStatus.expired) ...[
          JcfNote(
            icon: Icons.info_outline_rounded,
            tone: JcfTone.orange,
            child: Text(t.regExpiredNote),
          ),
          const SizedBox(height: 12),
        ],

        if (d.isConfirmed) ...[
          JcfButton(
            key: const ValueKey('open-cards'),
            label: t.regOpenQrCards,
            icon: Icons.qr_code_2_rounded,
            onPressed: () => context.push(registrationCardsRoute(d.reference)),
          ),
          const SizedBox(height: 12),
          if (p.beforeYouGo.isNotEmpty) ...[
            _SectionTitle(t.regBeforeYouGo),
            JcfCard(
              padding: const EdgeInsets.all(14),
              child: Text(p.beforeYouGo, style: JcfText.body),
            ),
            const SizedBox(height: 12),
          ],
        ],

        // The people.
        _SectionTitle(t.regPeopleTitle(d.participants.length)),
        JcfCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (i, person) in d.participants.indexed) ...[
                if (i > 0) const Divider(height: 1, color: JcfColors.line),
                _PersonRow(
                  person: person,
                  tierName: d.tierName,
                  onQr: d.isConfirmed
                      ? () => context.push(
                          registrationCardsRoute(
                            d.reference,
                            person: person.position,
                          ),
                        )
                      : null,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Rooms (D-200: the count is reserved; rooms are given at check-in).
        if (d.tierName.isNotEmpty) ...[
          _SectionTitle(t.regAccommodation),
          JcfCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.regRooms(d.roomCount, d.tierName),
                  style: JcfText.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: JcfColors.ink900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(t.regRoomsAssignedAtCheckIn, style: JcfText.meta),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        // What it cost, how it was paid, and the receipt.
        _SectionTitle(t.regPaymentTitle),
        JcfCard(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final line in d.priceLines)
                LabelValueRow(
                  label: line.quantity > 1
                      ? t.regLineTimes(line.label, line.quantity)
                      : line.label,
                  value: formatMoney(context, d.currency, line.amount),
                ),
              if (d.priceLines.isNotEmpty)
                const Divider(height: 16, color: JcfColors.line),
              LabelValueRow(
                label: d.isPaid ? t.regPaid : t.regTotal,
                value: formatMoney(
                  context,
                  d.currency,
                  d.payment?.amountPaid ?? d.amount,
                ),
                strong: true,
              ),
              if (d.payment != null)
                LabelValueRow(
                  label: t.regPaidWith,
                  value: paymentMethodLabel(t, d.payment!),
                ),
              if (d.hasReceipt)
                LabelValueRow(
                  key: const ValueKey('receipt-link'),
                  label: t.regReceipt,
                  value: d.receiptNumber,
                  onTap: () =>
                      context.push(registrationReceiptRoute(d.reference)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (p.hasDirections)
          JcfButton(
            key: const ValueKey('directions'),
            label: t.regDirections,
            icon: Icons.directions_rounded,
            variant: JcfButtonVariant.soft,
            onPressed: _directions,
          ),

        // Cancelling (D-12).
        if (d.cancelRule == CancelRule.allowed) ...[
          const SizedBox(height: 8),
          JcfButton(
            key: const ValueKey('cancel-place'),
            label: t.regCancelPlace,
            variant: JcfButtonVariant.ghost,
            loading: _busy && !pending,
            onPressed: _busy ? null : _cancel,
          ),
          if (d.isPaid && p.freeCancellationUntil != null)
            Text(
              t.regFreeCancellationUntil(
                fullDay(context, p.freeCancellationUntil!),
              ),
              textAlign: TextAlign.center,
              style: JcfText.meta,
            ),
        ],
        if (d.cancelRule == CancelRule.contactCentre) ...[
          const SizedBox(height: 12),
          Text(
            key: const ValueKey('contact-centre'),
            t.regCancelContactCentre,
            textAlign: TextAlign.center,
            style: JcfText.meta,
          ),
        ],
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8, top: 4),
    child: Semantics(header: true, child: Text(text, style: JcfText.title)),
  );
}

class _IconLine extends StatelessWidget {
  const _IconLine({required this.icon, required this.text, this.sub});

  final IconData icon;
  final String text;
  final String? sub;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 20, color: JcfColors.blue600),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text,
              style: JcfText.body.copyWith(
                fontWeight: FontWeight.w600,
                color: JcfColors.ink900,
              ),
            ),
            if (sub != null) Text(sub!, style: JcfText.meta),
          ],
        ),
      ),
    ],
  );
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.person,
    required this.tierName,
    required this.onQr,
  });

  final RegistrationParticipant person;
  final String tierName;
  final VoidCallback? onQr;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final meta = [
      if (tierName.isNotEmpty) tierName,
      ...person.addons,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 4, 8),
      child: Row(
        children: [
          ParticipantAvatar(participant: person),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  person.fullName,
                  style: JcfText.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: JcfColors.ink900,
                  ),
                ),
                if (meta.isNotEmpty) Text(meta, style: JcfText.meta),
              ],
            ),
          ),
          if (onQr != null)
            JcfIconButton(
              key: ValueKey('qr-${person.position}'),
              icon: Icons.qr_code_2_rounded,
              tooltip: t.regQrFor(person.fullName),
              flat: true,
              onPressed: onQr,
            ),
        ],
      ),
    );
  }
}
