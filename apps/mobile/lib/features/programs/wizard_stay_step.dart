import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import 'program_widgets.dart' show programFallbackImage;
import 'registration_widgets.dart' show formatMoney;
import 'registration_wizard_controller.dart';
import 'registration_wizard_models.dart';

/// Step 3 (7.13, 7.14): the room types with their photo, beds per room,
/// what this group needs ("3 people → 2 rooms", D-200), real
/// availability and price. A type without room for the group offers its
/// waitlist instead of disappearing (D-224).
class WizardStayStep extends ConsumerWidget {
  const WizardStayStep({super.key, required this.slug, required this.program});

  final String slug;
  final Program program;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final state = ref.watch(registrationWizardProvider(slug));
    final controller = ref.read(registrationWizardProvider(slug).notifier);
    final people = state.people.length;
    final showErrors = state.showErrors.contains(WizardStep.stay);
    final anyOpen = program.tiers.any((tier) => tier.hasRoomsFor(people));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!anyOpen) ...[
          JcfNote(
            key: const ValueKey('wizard-all-sold-out'),
            icon: Icons.hotel_rounded,
            tone: JcfTone.orange,
            child: Text(t.wizAllSoldOut),
          ),
          const SizedBox(height: 12),
        ],
        for (final tier in program.tiers) ...[
          _TierCard(
            program: program,
            tier: tier,
            people: people,
            selected: state.tierId == tier.id,
            onWaitlist: controller.onWaitlist(tier),
            onSelect: () => controller.selectTier(tier.id),
            onWaitlistChanged: (join) async {
              final ok = await controller.setWaitlist(tier, join);
              if (!ok && context.mounted) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(t.wizWaitlistFailed)));
              }
            },
          ),
          const SizedBox(height: 12),
        ],
        Text(t.wizPlacementNote, style: JcfText.small),
        if (showErrors && state.tierId == null) ...[
          const SizedBox(height: 12),
          JcfNote(
            key: const ValueKey('wizard-stay-error'),
            icon: Icons.error_outline_rounded,
            tone: JcfTone.rose,
            child: Text(t.wizChooseRoom),
          ),
        ],
      ],
    );
  }
}

class _TierCard extends StatefulWidget {
  const _TierCard({
    required this.program,
    required this.tier,
    required this.people,
    required this.selected,
    required this.onWaitlist,
    required this.onSelect,
    required this.onWaitlistChanged,
  });

  final Program program;
  final ProgramTier tier;
  final int people;
  final bool selected;
  final bool onWaitlist;
  final VoidCallback onSelect;
  final Future<void> Function(bool join) onWaitlistChanged;

  @override
  State<_TierCard> createState() => _TierCardState();
}

class _TierCardState extends State<_TierCard> {
  bool _busy = false;

  Future<void> _toggleWaitlist() async {
    setState(() => _busy = true);
    await widget.onWaitlistChanged(!widget.onWaitlist);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final tier = widget.tier;
    final open = tier.hasRoomsFor(widget.people);
    final rooms = tier.roomsNeeded(widget.people);
    final peopleText = t.wizPeopleCount(widget.people);
    final roomsText = t.wizRoomsCount(rooms);
    final (availability, tone) = tier.isSoldOut
        ? (t.wizFullyBooked, JcfTone.orange)
        : !open
        ? (t.wizNotEnoughRooms, JcfTone.orange)
        : tier.totalRooms == 0
        ? (t.wizAvailable, JcfTone.green)
        : (
            t.wizRoomsLeft(tier.roomsAvailable),
            tier.roomsAvailable <= 3 ? JcfTone.orange : JcfTone.green,
          );
    final price = t.progPerPerson(
      formatMoney(context, widget.program.currency, tier.pricePerPerson),
    );
    final details = [
      t.progBedsPerRoom(tier.bedsPerRoom),
      if (tier.description.isNotEmpty) tier.description,
    ].join(' · ');

    final body = Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  tier.name,
                  style: JcfText.title.copyWith(fontSize: 16),
                ),
              ),
              if (open)
                Icon(
                  widget.selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: widget.selected ? JcfColors.blue600 : JcfColors.ink400,
                ),
            ],
          ),
          Text(details, style: JcfText.meta),
          const SizedBox(height: 6),
          Semantics(
            label: t.wizRoomsForGroupSemantics(peopleText, roomsText),
            excludeSemantics: true,
            child: Text(
              t.wizRoomsForGroup(peopleText, roomsText),
              key: ValueKey('wizard-rooms-needed-${tier.id}'),
              style: JcfText.small.copyWith(
                fontWeight: FontWeight.w700,
                color: JcfColors.ink900,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              JcfBadge(label: availability, tone: tone),
              Text(
                price,
                style: JcfText.small.copyWith(
                  fontWeight: FontWeight.w700,
                  color: JcfColors.ink900,
                ),
              ),
            ],
          ),
          if (!open) ...[
            const SizedBox(height: 10),
            Text(
              widget.onWaitlist ? t.wizOnWaitlist : t.wizWaitlistNote,
              style: JcfText.small,
            ),
            const SizedBox(height: 8),
            JcfButton(
              key: ValueKey('wizard-waitlist-${tier.id}'),
              label: widget.onWaitlist ? t.wizLeaveWaitlist : t.wizJoinWaitlist,
              icon: widget.onWaitlist
                  ? Icons.notifications_off_rounded
                  : Icons.notifications_active_rounded,
              variant: widget.onWaitlist
                  ? JcfButtonVariant.ghost
                  : JcfButtonVariant.soft,
              size: JcfButtonSize.small,
              loading: _busy,
              onPressed: _toggleWaitlist,
            ),
          ],
        ],
      ),
    );

    final card = JcfCard(
      key: ValueKey('wizard-tier-${tier.id}'),
      padding: EdgeInsets.zero,
      flat: !widget.selected,
      borderColor: widget.selected ? JcfColors.blue600 : null,
      color: widget.selected ? JcfColors.sky25 : JcfColors.white,
      onTap: open ? widget.onSelect : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Opacity(
            opacity: open ? 1 : 0.55,
            child: RemoteImage(
              url: tier.photoUrl,
              asset: programFallbackImage,
              width: double.infinity,
              height: 96,
            ),
          ),
          body,
        ],
      ),
    );
    if (!open) return card;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: widget.selected,
      button: true,
      label: [
        tier.name,
        details,
        t.wizRoomsForGroupSemantics(peopleText, roomsText),
        availability,
        price,
      ].join('. '),
      excludeSemantics: true,
      child: card,
    );
  }
}
