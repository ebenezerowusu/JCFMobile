import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../downloads/download_controller.dart';
import '../downloads/download_models.dart';
import '../music/music_widgets.dart' show sizeLabel;
import '../practice/journey_models.dart';

/// The course of the student's current level, whose lessons 21.15 offers
/// to keep. Null for a guest, a member without a journey, or offline.
final currentLevelCourseProvider = FutureProvider.autoDispose<String?>((
  ref,
) async {
  if (!ref.watch(isLoggedInProvider)) return null;
  try {
    final journey = await ref.watch(journeyProvider.future);
    return journey.hasJourney ? journey.seriesSlug : null;
  } catch (_) {
    return null;
  }
});

/// Delete downloaded content (design 21.15): how many items and how much
/// space, what stays (progress, notes, certificates), and an option to
/// keep the current level's lessons.
Future<void> showDeleteDownloadsSheet(BuildContext context, WidgetRef ref) {
  return showJcfSheet<void>(
    context: context,
    builder: (_) => const _DeleteDownloadsSheet(),
  );
}

class _DeleteDownloadsSheet extends ConsumerStatefulWidget {
  const _DeleteDownloadsSheet();

  @override
  ConsumerState<_DeleteDownloadsSheet> createState() =>
      _DeleteDownloadsSheetState();
}

class _DeleteDownloadsSheetState extends ConsumerState<_DeleteDownloadsSheet> {
  bool _keepLevel = true;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final done = ref.watch(downloadControllerProvider).done;
    final course = ref.watch(currentLevelCourseProvider).asData?.value;
    final levelItems = course == null
        ? const <DownloadRecord>[]
        : done.where((r) => r.courseSlug == course).toList();
    final canKeep = levelItems.isNotEmpty;
    final keep = canKeep && _keepLevel;
    final deleting = keep
        ? done.where((r) => r.courseSlug != course).toList()
        : done;
    int bytes(List<DownloadRecord> list) =>
        list.fold(0, (sum, r) => sum + r.sizeBytes);

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: t.stDeleteAllTitle,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(t.stDeleteAllTitle, style: JcfText.h2),
            ),
            const SizedBox(height: 4),
            Text(
              t.stDeleteAllSummary(
                done.length,
                sizeLabel(context, bytes(done)),
              ),
              style: JcfText.body,
            ),
            const SizedBox(height: 12),
            JcfNote(
              icon: Icons.check_circle_outline_rounded,
              tone: JcfTone.green,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.stDeleteAllStays),
                  const SizedBox(height: 4),
                  Text(t.stDeleteAllAgain),
                ],
              ),
            ),
            if (canKeep) ...[
              const SizedBox(height: 6),
              JcfSettingsSwitchRow(
                key: const ValueKey('st-keep-level'),
                title: t.stKeepLevelLessons,
                value: _keepLevel,
                onChanged: (v) => setState(() => _keepLevel = v),
              ),
            ],
            const SizedBox(height: 12),
            JcfButton(
              key: const ValueKey('st-delete-confirm'),
              label: t.stDeleteItems(
                deleting.length,
                sizeLabel(context, bytes(deleting)),
              ),
              variant: JcfButtonVariant.danger,
              loading: _busy,
              onPressed: deleting.isEmpty
                  ? null
                  : () async {
                      setState(() => _busy = true);
                      final nav = Navigator.of(context);
                      final messenger = ScaffoldMessenger.maybeOf(context);
                      await ref
                          .read(downloadControllerProvider.notifier)
                          .deleteAll(keepCourse: keep ? course : null);
                      nav.pop();
                      messenger?.showSnackBar(
                        SnackBar(content: Text(t.stDownloadsDeleted)),
                      );
                    },
            ),
            const SizedBox(height: 8),
            JcfButton(
              key: const ValueKey('st-delete-cancel'),
              label: t.pfCancel,
              variant: JcfButtonVariant.ghost,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
