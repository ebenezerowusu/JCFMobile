import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/states/app_states.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../profile/profile_models.dart';
import '../support/support_models.dart';
import 'settings_widgets.dart';

/// Data and privacy (design 21.9): what others see, helping us improve,
/// and your data — a copy (D-89) or deleting the account (D-88; the app
/// stores require an in-app path). Both are requests the office completes
/// within 30 days; gift and order records are kept as the law requires.
class DataPrivacyScreen extends ConsumerWidget {
  const DataPrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final signedIn = ref.watch(isLoggedInProvider);
    return SettingsScaffold(
      title: t.stDataPrivacy,
      children: [
        if (signedIn) const _WhatOthersSee(),
        const _HelpingUsImprove(),
        if (signedIn)
          const _YourData()
        else ...[
          const SizedBox(height: 16),
          JcfNote(
            icon: Icons.lock_outline_rounded,
            child: Text(t.stPrivacyGuestNote),
          ),
          const SizedBox(height: 10),
          JcfButton(
            key: const ValueKey('st-privacy-sign-in'),
            label: t.signIn,
            variant: JcfButtonVariant.outline,
            onPressed: () => context.push('/login'),
          ),
        ],
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => context.push('/legal/privacy'),
            child: Text(t.stReadPrivacyPolicy),
          ),
        ),
      ],
    );
  }
}

class _WhatOthersSee extends ConsumerStatefulWidget {
  const _WhatOthersSee();

  @override
  ConsumerState<_WhatOthersSee> createState() => _WhatOthersSeeState();
}

class _WhatOthersSeeState extends ConsumerState<_WhatOthersSee> {
  bool? _groups;
  bool? _testimonies;

  Future<void> _save({bool? groups, bool? testimonies}) async {
    final t = AppLocalizations.of(context)!;
    final before = (_groups, _testimonies);
    setState(() {
      if (groups != null) _groups = groups;
      if (testimonies != null) _testimonies = testimonies;
    });
    try {
      await ref
          .read(profileRepositoryProvider)
          .setPreferences(
            showNameInGroups: groups,
            showNameOnTestimonies: testimonies,
          );
      ref.invalidate(myProfileProvider);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _groups = before.$1;
        _testimonies = before.$2;
      });
      settingsSnack(context, t.stSaveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final profile = ref.watch(myProfileProvider).asData?.value;
    final groups = _groups ?? profile?.showNameInGroups ?? true;
    final testimonies = _testimonies ?? profile?.showNameOnTestimonies ?? false;
    final ready = profile != null;
    return JcfSettingsGroup(
      title: t.stWhatOthersSee,
      children: [
        JcfSettingsSwitchRow(
          key: const ValueKey('st-name-groups'),
          title: t.stNameInGroups,
          subtitle: t.stNameInGroupsSub,
          value: groups,
          onChanged: ready ? (v) => _save(groups: v) : null,
        ),
        JcfSettingsSwitchRow(
          key: const ValueKey('st-name-testimonies'),
          title: t.stNameOnTestimonies,
          subtitle: t.stNameOnTestimoniesSub,
          value: testimonies,
          onChanged: ready ? (v) => _save(testimonies: v) : null,
        ),
      ],
    );
  }
}

class _HelpingUsImprove extends ConsumerWidget {
  const _HelpingUsImprove();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final prefs = ref.watch(improvePrefsProvider).asData?.value;
    final ctrl = ref.read(improvePrefsProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JcfSettingsGroup(
          title: t.stHelpingImprove,
          children: [
            JcfSettingsSwitchRow(
              key: const ValueKey('st-usage'),
              title: t.stUsageStats,
              subtitle: t.stUsageStatsSub,
              value: prefs?.usageStats ?? true,
              onChanged: prefs == null ? null : (v) => ctrl.set(usageStats: v),
            ),
            JcfSettingsSwitchRow(
              key: const ValueKey('st-crash'),
              title: t.stCrashReports,
              subtitle: t.stCrashReportsSub,
              value: prefs?.crashReports ?? true,
              onChanged: prefs == null
                  ? null
                  : (v) => ctrl.set(crashReports: v),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(t.stNoAnalyticsNote, style: JcfText.meta),
        ),
      ],
    );
  }
}

String _date(BuildContext context, DateTime? when) => when == null
    ? ''
    : DateFormat.yMMMd(
        Localizations.localeOf(context).toLanguageTag(),
      ).format(when);

class _YourData extends ConsumerStatefulWidget {
  const _YourData();

  @override
  ConsumerState<_YourData> createState() => _YourDataState();
}

class _YourDataState extends ConsumerState<_YourData> {
  bool _busy = false;

  Future<void> _export() async {
    final t = AppLocalizations.of(context)!;
    final ok = await confirmAction(
      context,
      title: t.stExportConfirmTitle,
      body: t.stExportConfirmBody,
      confirmLabel: t.stExportConfirm,
      cancelLabel: t.pfCancel,
      destructive: false,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(supportRepositoryProvider).requestExport();
      ref.invalidate(privacyStatusProvider);
      if (mounted) settingsSnack(context, t.stExportRequested);
    } catch (_) {
      if (mounted) settingsSnack(context, t.stSaveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancelDeletion() async {
    final t = AppLocalizations.of(context)!;
    final ok = await confirmAction(
      context,
      title: t.stCancelDeletionTitle,
      body: t.stCancelDeletionBody,
      confirmLabel: t.stCancelDeletion,
      cancelLabel: t.stKeepRequest,
      destructive: false,
    );
    if (!ok || !mounted) return;
    try {
      await ref.read(supportRepositoryProvider).cancelDeletion();
      ref.invalidate(privacyStatusProvider);
      if (mounted) settingsSnack(context, t.stDeletionCancelled);
    } on SupportRejected {
      if (mounted) settingsSnack(context, t.stDeletionNotCancellable);
    } catch (_) {
      if (mounted) settingsSnack(context, t.stSaveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final status = ref.watch(privacyStatusProvider).asData?.value;
    final export = status?.dataExport;
    final deletion = status?.accountDeletion;
    final exportOpen = export != null && export.isOpen;
    final deletionOpen = deletion != null && deletion.isOpen;
    return JcfSettingsGroup(
      title: t.stYourData,
      children: [
        JcfSettingsRow(
          key: const ValueKey('st-export'),
          title: t.stGetCopy,
          subtitle: exportOpen
              ? t.stExportPending(_date(context, export.dueBy))
              : export?.status == 'completed'
              ? t.stExportSent(_date(context, export!.completedAt))
              : t.stGetCopySub,
          trailing: _busy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : null,
          onTap: exportOpen || _busy ? null : _export,
        ),
        JcfSettingsRow(
          key: const ValueKey('st-delete-account'),
          title: deletionOpen ? t.stDeletionRequested : t.stDeleteAccount,
          subtitle: deletionOpen
              ? (deletion.isPending
                    ? t.stDeletionPendingSub(_date(context, deletion.dueBy))
                    : t.stDeletionInProgressSub)
              : t.stDeleteAccountSub,
          destructive: !deletionOpen,
          onTap: deletionOpen
              ? (deletion.isPending ? _cancelDeletion : null)
              : () => context.push('/settings/privacy/delete-account'),
        ),
      ],
    );
  }
}

/// Asking to delete the account (21.9 → D-88): what happens, what is kept,
/// an optional reason, then a confirmation. The office completes it within
/// 30 days; the person can cancel while it is still waiting.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _reason = TextEditingController();
  bool _understood = false;
  bool _busy = false;
  PrivacyRequest? _sent;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final t = AppLocalizations.of(context)!;
    final ok = await confirmAction(
      context,
      title: t.stDeleteConfirmTitle,
      body: t.stDeleteConfirmBody,
      confirmLabel: t.stDeleteConfirm,
      cancelLabel: t.stKeepAccount,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      final request = await ref
          .read(supportRepositoryProvider)
          .requestDeletion(reason: _reason.text);
      ref.invalidate(privacyStatusProvider);
      if (mounted) setState(() => _sent = request);
    } catch (_) {
      if (mounted) settingsSnack(context, t.stSaveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final sent = _sent;
    if (sent != null) {
      return SettingsScaffold(
        title: t.stDeleteAccount,
        children: [
          const SizedBox(height: 24),
          AppSuccessState(
            title: t.stDeletionSentTitle,
            subtitle: t.stDeletionSentBody(_date(context, sent.dueBy)),
            actionLabel: t.stDone,
            onAction: () => context.pop(),
          ),
        ],
      );
    }
    return SettingsScaffold(
      title: t.stDeleteAccount,
      bottom: JcfButton(
        key: const ValueKey('st-delete-account-submit'),
        label: t.stRequestDeletion,
        variant: JcfButtonVariant.danger,
        loading: _busy,
        onPressed: _understood ? _submit : null,
      ),
      children: [
        const SizedBox(height: 8),
        Semantics(
          header: true,
          child: Text(t.stDeleteAccountTitle, style: JcfText.h2),
        ),
        const SizedBox(height: 10),
        for (final line in [
          t.stDeleteWhat30Days,
          t.stDeleteWhatSignedOut,
          t.stDeleteWhatRemoved,
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(Icons.circle, size: 8, color: JcfColors.ink500),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(line, style: JcfText.body)),
              ],
            ),
          ),
        const SizedBox(height: 4),
        JcfNote(
          icon: Icons.receipt_long_rounded,
          tone: JcfTone.gold,
          child: Text(t.stDeleteKept),
        ),
        const SizedBox(height: 16),
        JcfTextField(
          key: const ValueKey('st-delete-reason'),
          label: t.stDeleteReason,
          controller: _reason,
          maxLines: 3,
        ),
        const SizedBox(height: 8),
        MergeSemantics(
          child: CheckboxListTile(
            key: const ValueKey('st-delete-understood'),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _understood,
            onChanged: (v) => setState(() => _understood = v ?? false),
            title: Text(t.stDeleteUnderstood, style: JcfText.body),
          ),
        ),
      ],
    );
  }
}
