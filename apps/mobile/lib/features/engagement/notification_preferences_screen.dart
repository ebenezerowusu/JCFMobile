import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import '../notifications/notification_permission_service.dart';
import '../notifications/notification_permission_state.dart';
import 'engagement_repository.dart';
import 'notifications_controller.dart';

/// Whether the phone lets JCF show notifications at all (the 13.7 banner).
final _phoneNotificationsProvider = FutureProvider.autoDispose<bool>((
  ref,
) async {
  final status = await ref
      .read(notificationPermissionServiceProvider)
      .getStatus();
  return switch (status) {
    NotificationPermissionStatus.authorized ||
    NotificationPermissionStatus.provisionallyAuthorized ||
    NotificationPermissionStatus.unknown ||
    NotificationPermissionStatus.unsupported ||
    NotificationPermissionStatus.error => true,
    _ => false,
  };
});

/// Formats "22:00" in the reader's clock style.
String _clock(BuildContext context, String hhmm) {
  final parts = hhmm.split(':');
  final time = TimeOfDay(
    hour: int.tryParse(parts.first) ?? 0,
    minute: parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0,
  );
  return MaterialLocalizations.of(context).formatTimeOfDay(time);
}

String _hhmm(TimeOfDay time) =>
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}';

/// Notification preferences (design 13.7, D-86): grouped by what people
/// care about, stored on the server so a push stops at the source. The
/// phone's own permission is shown on top.
class NotificationPreferencesScreen extends ConsumerStatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  ConsumerState<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends ConsumerState<NotificationPreferencesScreen> {
  NotificationPreferences? _prefs;

  /// Saves [changes] at once (optimistic), putting the old value back when
  /// the server refuses.
  Future<void> _save(Map<String, Object> changes) async {
    final before = _prefs;
    if (before == null) return;
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _prefs = before.apply(changes));
    try {
      final saved = await ref
          .read(engagementRepositoryProvider)
          .updateNotificationPreferences(changes);
      if (mounted) setState(() => _prefs = saved);
    } catch (_) {
      if (mounted) setState(() => _prefs = before);
      messenger.showSnackBar(SnackBar(content: Text(t.prefsSaveFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(notificationPreferencesProvider);
    _prefs ??= async.asData?.value;
    final phoneOn =
        ref.watch(_phoneNotificationsProvider).asData?.value ?? true;

    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
              child: Row(
                children: [
                  JcfIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: t.back,
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go('/notifications'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(t.notificationsTitle, style: JcfText.h2),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _prefs != null
                  ? _body(context, t, _prefs!, phoneOn)
                  : async.hasError
                  ? ListView(
                      children: [
                        LearningPlaceholder(
                          icon: Icons.wifi_off_rounded,
                          title: t.prefsErrorTitle,
                          body: t.learnErrorBody,
                          actionLabel: t.learnRetry,
                          onAction: () =>
                              ref.invalidate(notificationPreferencesProvider),
                        ),
                      ],
                    )
                  : const Center(child: CircularProgressIndicator()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    AppLocalizations t,
    NotificationPreferences prefs,
    bool phoneOn,
  ) {
    final topics = [
      ('announcements', t.prefsAnnouncements, t.prefsAnnouncementsSub),
      ('replies', t.prefsReplies, t.prefsRepliesSub),
      ('reminders', t.prefsReminders, t.prefsRemindersSub),
      ('daily_inspiration', t.prefsInspiration, t.prefsInspirationSub),
      ('giving', t.prefsGiving, t.prefsGivingSub),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        if (!phoneOn) ...[
          JcfNote(
            tone: JcfTone.gold,
            icon: Icons.notifications_off_outlined,
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Text(t.prefsPhoneOff, style: JcfText.small),
                TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: () => context.push('/settings/notifications'),
                  child: Text(t.prefsTurnOn, style: JcfText.link),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        for (final (field, title, sub) in topics) ...[
          JcfCard(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 6, 6),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: JcfText.title.copyWith(fontSize: 15)),
                      Text(sub, style: JcfText.meta),
                    ],
                  ),
                ),
                JcfSwitch(
                  key: ValueKey('pref-$field'),
                  value: prefs.topic(field),
                  semanticsLabel: title,
                  onChanged: (v) => _save({field: v}),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 4),
        Text(
          t.prefsAlsoSendBy.toUpperCase(),
          style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            JcfChip(
              key: const ValueKey('pref-sms'),
              label: t.prefsSmsBookings,
              selected: prefs.smsBookings,
              onTap: () => _save({'sms_bookings': !prefs.smsBookings}),
            ),
            JcfChip(
              key: const ValueKey('pref-email'),
              label: t.prefsEmail,
              selected: prefs.email,
              onTap: () => _save({'email': !prefs.email}),
            ),
          ],
        ),
        const SizedBox(height: 12),
        JcfCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          onTap: () => _quietHours(context, t, prefs),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    t.prefsQuietHours,
                    style: JcfText.title.copyWith(fontSize: 15),
                  ),
                ),
                Flexible(
                  child: Text(
                    prefs.quietHoursEnabled
                        ? t.prefsQuietRange(
                            _clock(context, prefs.quietStart),
                            _clock(context, prefs.quietEnd),
                          )
                        : t.prefsQuietOff,
                    textAlign: TextAlign.end,
                    style: JcfText.small,
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: JcfColors.ink400,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(t.prefsAlwaysSent, style: JcfText.meta),
      ],
    );
  }

  Future<void> _quietHours(
    BuildContext context,
    AppLocalizations t,
    NotificationPreferences prefs,
  ) async {
    var enabled = prefs.quietHoursEnabled;
    var start = prefs.quietStart;
    var end = prefs.quietEnd;
    TimeOfDay parse(String v) {
      final p = v.split(':');
      return TimeOfDay(
        hour: int.tryParse(p.first) ?? 0,
        minute: p.length > 1 ? int.tryParse(p[1]) ?? 0 : 0,
      );
    }

    final save = await showJcfSheet<bool>(
      context: context,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, setSheet) => SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(t.prefsQuietHours, style: JcfText.h2),
                const SizedBox(height: 6),
                Text(t.prefsQuietSheetBody, style: JcfText.small),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(t.prefsQuietUse, style: JcfText.title),
                    ),
                    JcfSwitch(
                      value: enabled,
                      semanticsLabel: t.prefsQuietUse,
                      onChanged: (v) => setSheet(() => enabled = v),
                    ),
                  ],
                ),
                for (final (label, isStart) in [
                  (t.prefsQuietFrom, true),
                  (t.prefsQuietUntil, false),
                ])
                  JcfListRow(
                    title: label,
                    trailing: Text(
                      _clock(sheet, isStart ? start : end),
                      style: JcfText.title,
                    ),
                    onTap: !enabled
                        ? null
                        : () async {
                            final picked = await showTimePicker(
                              context: sheet,
                              initialTime: parse(isStart ? start : end),
                            );
                            if (picked == null) return;
                            setSheet(() {
                              if (isStart) {
                                start = _hhmm(picked);
                              } else {
                                end = _hhmm(picked);
                              }
                            });
                          },
                  ),
                const SizedBox(height: 12),
                JcfButton(
                  label: t.prefsSave,
                  onPressed: () => Navigator.of(sheet).pop(true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (save == true) {
      await _save({
        'quiet_hours_enabled': enabled,
        'quiet_start': start,
        'quiet_end': end,
      });
    }
  }
}
