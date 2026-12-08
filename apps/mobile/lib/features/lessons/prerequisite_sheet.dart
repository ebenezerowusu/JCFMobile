import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../learning/learning_models.dart';
import '../learning/learning_widgets.dart' show lessonTypeIcon, lessonTypeLabel;
import 'learn_widgets.dart';
import 'teaching_models.dart';

/// "Finish this first" (design 5.14): names the lesson to do first and
/// takes the reader there.
///
/// [lessonTitle] is the lesson that is waiting. [onOpen] overrides the
/// default of pushing the prerequisite's page.
Future<void> showPrerequisiteSheet(
  BuildContext context, {
  required PrerequisiteInfo prerequisite,
  required String lessonTitle,
  VoidCallback? onOpen,
}) {
  return showJcfSheet<void>(
    context: context,
    builder: (sheetContext) {
      final t = AppLocalizations.of(sheetContext)!;
      final slug = prerequisite.slug;
      final type = lessonTypeFrom(prerequisite.lessonType);
      final minutes = minutesOf(prerequisite.durationSeconds);
      final status = switch (prerequisite.status) {
        'completed' => t.learnStatusCompleted,
        'in_progress' => t.learnStatusInProgress,
        'not_started' => t.learnStatusNotStarted,
        _ => null,
      };
      final meta = prerequisite.lessonType == null
          ? (status ?? '')
          : [
              lessonTypeLabel(t, type),
              if (minutes != null) t.minutesShort(minutes),
              ?status,
            ].join(' · ');

      return SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: JcfIconTile(
                  icon: Icons.lock_clock_rounded,
                  tone: JcfTone.orange,
                  size: 60,
                ),
              ),
              const SizedBox(height: 14),
              Semantics(
                header: true,
                child: Text(t.learnPrerequisiteTitle, style: JcfText.h2),
              ),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  children: boldPlaceholders(
                    (m) => t.learnPrerequisiteUnlock(m[0], m[1]),
                    [prerequisite.title, lessonTitle],
                  ),
                ),
                style: JcfText.body,
              ),
              const SizedBox(height: 14),
              JcfCard(
                flat: true,
                borderColor: JcfColors.blue600,
                color: JcfColors.sky25,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    JcfIconTile(
                      icon: lessonTypeIcon(type),
                      size: 44,
                      rounded: true,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(prerequisite.title, style: JcfText.title),
                          if (meta.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(meta, style: JcfText.meta),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (slug != null || onOpen != null) ...[
                const SizedBox(height: 18),
                JcfButton(
                  label: t.learnOpenPrerequisite(prerequisite.title),
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    if (onOpen != null) {
                      onOpen();
                    } else {
                      context.push('/lessons/$slug');
                    }
                  },
                ),
              ],
              const SizedBox(height: 6),
              JcfButton(
                label: t.learnNotNow,
                variant: JcfButtonVariant.ghost,
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
        ),
      );
    },
  );
}
