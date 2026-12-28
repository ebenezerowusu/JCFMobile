import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import 'engagement_repository.dart';
import 'notifications_controller.dart';

final _notificationProvider = FutureProvider.autoDispose
    .family<AppNotification, String>(
      (ref, id) => ref.watch(engagementRepositoryProvider).notification(id),
    );

/// Notification detail (design 13.4): only for a message with no other
/// home (a staff message, a group decision). The tile, when, title and
/// body, why it was sent with a link to preferences, and Delete.
class NotificationDetailScreen extends ConsumerWidget {
  const NotificationDetailScreen({super.key, required this.id, this.initial});

  final String id;
  final AppNotification? initial;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(engagementRepositoryProvider).deleteNotification(id);
      ref.invalidate(inboxProvider);
      ref.invalidate(unreadNotificationCountProvider);
      messenger.showSnackBar(SnackBar(content: Text(t.notificationDeleted)));
      if (context.mounted) {
        context.canPop() ? context.pop() : context.go('/notifications');
      }
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(t.genericError)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final async = initial != null
        ? AsyncValue.data(initial!)
        : ref.watch(_notificationProvider(id));
    return Scaffold(
      backgroundColor: JcfColors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: JcfIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: t.back,
                  onPressed: () => context.canPop()
                      ? context.pop()
                      : context.go('/notifications'),
                ),
              ),
            ),
            Expanded(
              child: async.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => ListView(
                  children: [
                    LearningPlaceholder(
                      icon: Icons.notifications_off_outlined,
                      title: t.notificationDetailMissing,
                      body: t.learnErrorBody,
                    ),
                  ],
                ),
                data: (n) => _body(context, t, n),
              ),
            ),
            if (async.hasValue)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: JcfButton(
                  key: const ValueKey('notification-delete'),
                  label: t.notificationDelete,
                  icon: Icons.delete_outline_rounded,
                  variant: JcfButtonVariant.danger,
                  onPressed: () => _delete(context, ref),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, AppLocalizations t, AppNotification n) {
    final locale = Localizations.localeOf(context).toString();
    final when = DateTime.tryParse(n.createdAt ?? '')?.toLocal();
    final (icon, tone) = notificationLook(n.type);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: JcfIconTile(icon: icon, tone: tone, size: 52, rounded: true),
        ),
        const SizedBox(height: 12),
        if (when != null)
          Text(
            '${DateFormat.yMMMEd(locale).format(when)}, '
            '${DateFormat.jm(locale).format(when)}',
            style: JcfText.meta,
          ),
        const SizedBox(height: 8),
        Semantics(header: true, child: Text(n.title, style: JcfText.h2)),
        if (n.body.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            n.body,
            style: JcfText.body.copyWith(
              fontSize: 15.5,
              height: 1.7,
              color: JcfColors.ink700,
            ),
          ),
        ],
        const SizedBox(height: 24),
        Text(t.notificationDetailWhy, style: JcfText.meta),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: EdgeInsets.zero,
            ),
            onPressed: () => context.push('/notifications/preferences'),
            child: Text(t.notificationDetailChangePrefs, style: JcfText.link),
          ),
        ),
      ],
    );
  }
}
