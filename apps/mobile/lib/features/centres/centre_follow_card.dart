import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import 'centre_finder_controller.dart';
import 'centre_sheets.dart';

/// "Follow this centre" (design 14.10): its news and changes to times.
/// Hidden until the centre's page has loaded, and when it fails.
class CentreFollowCard extends ConsumerWidget {
  const CentreFollowCard({super.key, required this.centreId});

  final String centreId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final centre = ref.watch(centreDetailProvider(centreId)).asData?.value;
    if (centre == null) return const SizedBox.shrink();
    return JcfCard(
      key: const ValueKey('centre-follow-card'),
      padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 6, 8),
      child: Row(
        children: [
          const JcfIconTile(
            icon: Icons.notifications_active_outlined,
            tone: JcfTone.blue,
            size: 40,
            rounded: true,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.centreFollowCardTitle, style: JcfText.title),
                Text(t.centreFollowCardBody, style: JcfText.meta),
              ],
            ),
          ),
          JcfSwitch(
            value: centre.isFollowing,
            semanticsLabel: t.centreFollowCardTitle,
            onChanged: (_) => toggleCentreFollow(context, ref, centre),
          ),
        ],
      ),
    );
  }
}
