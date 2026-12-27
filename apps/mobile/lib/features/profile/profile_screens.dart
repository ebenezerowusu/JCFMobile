import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../centres/centre_models.dart';
import '../centres/centre_services.dart';
import '../donations/give_widgets.dart' show CosmicPanel;
import 'profile_models.dart';
import 'profile_widgets.dart';
import 'sign_out_dialog.dart';

// ---------------------------------------------------------------------------
// 20.1 My profile
// ---------------------------------------------------------------------------

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final value = ref.watch(myProfileProvider);
    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: ProfileAsync<ProfileData?>(
        value: value,
        onRetry: () => ref.invalidate(myProfileProvider),
        builder: (profile) {
          if (profile == null) {
            return SafeArea(
              child: Column(
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: JcfIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: t.back,
                        onPressed: () => context.canPop()
                            ? context.pop()
                            : context.go('/home'),
                      ),
                    ),
                  ),
                  const Expanded(child: ProfileSignIn()),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(myProfileProvider),
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _ProfileHeader(profile: profile),
                Padding(
                  padding: profilePadding(context, top: 14),
                  child: _ProfileBody(profile: profile),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProfileHeader extends ConsumerWidget {
  const _ProfileHeader({required this.profile});
  final ProfileData profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final level = profile.student?.levelNumber;
    return CosmicPanel(
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.paddingOf(context).top + 8,
        16,
        22,
      ),
      child: Column(
        children: [
          Row(
            children: [
              JcfIconButton(
                key: const ValueKey('pf-back'),
                icon: Icons.arrow_back_rounded,
                tooltip: t.back,
                onDark: true,
                onPressed: () =>
                    context.canPop() ? context.pop() : context.go('/home'),
              ),
              const Spacer(),
              TextButton(
                key: const ValueKey('pf-edit'),
                style: TextButton.styleFrom(
                  foregroundColor: JcfColors.white,
                  minimumSize: const Size(48, 48),
                ),
                onPressed: () => context.push('/profile/personal'),
                child: Text(
                  t.pfEdit,
                  style: JcfText.link.copyWith(color: JcfColors.white),
                ),
              ),
            ],
          ),
          Semantics(
            button: true,
            label: t.pfChangePhotoFor(profile.fullName),
            excludeSemantics: true,
            child: InkWell(
              key: const ValueKey('pf-avatar'),
              customBorder: const CircleBorder(),
              onTap: () => showProfilePhotoSheet(context, ref, profile),
              child: ProfileAvatar(
                name: profile.fullName,
                photoUrl: profile.photoUrl,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            profile.fullName,
            textAlign: TextAlign.center,
            style: JcfText.h2.copyWith(
              color: JcfColors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              if (profile.isMember) _HeroBadge(t.memberChip),
              if (profile.isStudent)
                _HeroBadge(
                  level == null ? t.studentChip : t.pfStudentLevel(level),
                ),
            ],
          ),
          if (profile.centreName.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              profile.centreName,
              textAlign: TextAlign.center,
              style: JcfText.small.copyWith(color: const Color(0xFFDCE6FF)),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  const _HeroBadge(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(JcfRadii.pill),
    ),
    child: Text(
      label,
      style: JcfText.meta.copyWith(
        color: JcfColors.white,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody({required this.profile});
  final ProfileData profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final contact = [
      if (profile.email.isNotEmpty) profile.email,
      if (profile.phone.isNotEmpty) profile.phone,
    ].join(' · ');
    final status = [
      if (profile.isMember) t.memberChip,
      if (profile.isStudent)
        profile.student?.levelNumber == null
            ? t.studentChip
            : t.pfStudentLevelLong(profile.student!.levelNumber!),
    ].join(' · ');
    final menu = <(String, String, String, String)>[
      (
        'pf-menu-personal',
        t.pfPersonalInfo,
        t.pfPersonalInfoSub,
        '/profile/personal',
      ),
      (
        'pf-menu-contact',
        t.pfContactInfo,
        contact.isEmpty ? t.pfNotGiven : contact,
        '/profile/contact',
      ),
      (
        'pf-menu-centre',
        t.pfPreferredCentre,
        profile.centreName.isEmpty ? t.pfNoCentre : profile.centreName,
        '/profile/centre',
      ),
      (
        'pf-menu-status',
        t.pfStatusTitle,
        status.isEmpty ? t.pfNoStatus : status,
        '/profile/status',
      ),
      ('pf-menu-activity', t.myActivity, t.pfActivitySub, '/profile/activity'),
      ('pf-menu-changes', t.pfChangesTitle, t.pfChangesSub, '/profile/changes'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (profile.pendingCount > 0) ...[
          Semantics(
            button: true,
            child: InkWell(
              key: const ValueKey('pf-pending-note'),
              borderRadius: BorderRadius.circular(JcfRadii.md),
              onTap: () => context.push('/profile/changes'),
              child: JcfNote(
                icon: Icons.schedule_rounded,
                tone: JcfTone.orange,
                child: Text(t.pfPendingNote(profile.pendingFields.length)),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        JcfCard(
          key: const ValueKey('pf-card-row'),
          padding: const EdgeInsets.all(12),
          onTap: () => context.push('/profile/card'),
          child: Row(
            children: [
              const JcfIconTile(
                icon: Icons.badge_outlined,
                tone: JcfTone.blue,
                size: 44,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.membershipCardTitle, style: JcfText.title),
                    Text(
                      profile.membershipNumber == null
                          ? t.pfCardWorksOffline
                          : t.pfCardRowSub(profile.membershipNumber!),
                      style: JcfText.meta,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF8A97B8)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        JcfCard(
          flat: true,
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (key, title, sub, route) in menu)
                JcfListRow(
                  key: ValueKey(key),
                  title: title,
                  subtitle: sub,
                  showChevron: true,
                  onTap: () => context.push(route),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        JcfButton(
          key: const ValueKey('pf-sign-out'),
          label: t.signOutConfirm,
          variant: JcfButtonVariant.danger,
          icon: Icons.logout_rounded,
          onPressed: () => showSignOutDialog(context, ref),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 20.3 Change profile photo (a sheet)
// ---------------------------------------------------------------------------

Future<void> showProfilePhotoSheet(
  BuildContext context,
  WidgetRef ref,
  ProfileData profile,
) async {
  final t = AppLocalizations.of(context)!;
  final draft = ref.read(profileDraftProvider);
  final hasPhoto = draft.photo != null || (profile.photoUrl ?? '').isNotEmpty;
  final choice = await showJcfSheet<String>(
    context: context,
    builder: (sheet) => SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(t.pfPhotoTitle, style: JcfText.h2),
          ),
          const SizedBox(height: 12),
          JcfNote(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: ProfileAvatar(
                    name: profile.fullName,
                    photoUrl: profile.photoUrl,
                    photo: draft.photo,
                    size: 56,
                    border: false,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    profile.photosEnabled
                        ? t.pfPhotoNote
                        : t.pfPhotosUnavailable,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          JcfCard(
            flat: true,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                if (profile.photosEnabled) ...[
                  JcfListRow(
                    key: const ValueKey('pf-photo-camera'),
                    leading: const Icon(
                      Icons.photo_camera_outlined,
                      color: JcfColors.blue600,
                    ),
                    title: t.pfTakePhoto,
                    onTap: () => Navigator.of(sheet).pop('camera'),
                  ),
                  JcfListRow(
                    key: const ValueKey('pf-photo-gallery'),
                    leading: const Icon(
                      Icons.photo_library_outlined,
                      color: JcfColors.blue600,
                    ),
                    title: t.pfChoosePhoto,
                    onTap: () => Navigator.of(sheet).pop('gallery'),
                  ),
                ],
                if (hasPhoto)
                  JcfListRow(
                    key: const ValueKey('pf-photo-remove'),
                    leading: const Icon(
                      Icons.delete_outline_rounded,
                      color: JcfColors.rose,
                    ),
                    title: t.pfRemovePhoto,
                    onTap: () => Navigator.of(sheet).pop('remove'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          JcfButton(
            key: const ValueKey('pf-photo-cancel'),
            label: t.pfCancel,
            variant: JcfButtonVariant.ghost,
            onPressed: () => Navigator.of(sheet).pop(),
          ),
        ],
      ),
    ),
  );
  if (choice == null || !context.mounted) return;
  if (choice == 'remove') {
    if (draft.photo != null) {
      ref.read(profileDraftProvider.notifier).undo(photoField);
      return;
    }
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t.pfRemovePhotoTitle),
        content: Text(t.pfRemovePhotoBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(t.pfCancel),
          ),
          TextButton(
            key: const ValueKey('pf-photo-remove-confirm'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(t.pfRemovePhoto),
          ),
        ],
      ),
    );
    if (sure != true || !context.mounted) return;
    try {
      await ref.read(profileRepositoryProvider).removePhoto();
      ref.invalidate(myProfileProvider);
      ref.invalidate(membershipCardProvider);
      if (context.mounted) profileSnack(context, t.pfPhotoRemoved);
    } catch (error) {
      if (context.mounted) profileSnack(context, profileError(t, error));
    }
    return;
  }
  final bytes = await ref
      .read(profilePhotoPickerProvider)
      .pick(choice == 'camera' ? PhotoSource.camera : PhotoSource.gallery);
  if (bytes == null || !context.mounted) return;
  ref.read(profileDraftProvider.notifier).setPhoto(bytes);
  profileSnack(
    context,
    t.pfPhotoAdded,
    action: SnackBarAction(
      label: t.pfReviewChanges,
      onPressed: () => context.push('/profile/review'),
    ),
  );
}

// ---------------------------------------------------------------------------
// Shared edit-screen pieces
// ---------------------------------------------------------------------------

/// "Review changes", enabled once something differs from the record.
class _ReviewBottom extends ConsumerWidget {
  const _ReviewBottom();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final count = ref.watch(profileDraftProvider.select((d) => d.count));
    return ProfileBottom(
      children: [
        JcfButton(
          key: const ValueKey('pf-review'),
          label: count == 0 ? t.pfReviewChanges : t.pfReviewChangesCount(count),
          onPressed: count == 0 ? null : () => context.push('/profile/review'),
        ),
      ],
    );
  }
}

/// A text field bound to the draft for one record field.
class _DraftField extends ConsumerStatefulWidget {
  const _DraftField({
    required this.field,
    required this.profile,
    this.keyboardType,
    this.optional = false,
  });

  final String field;
  final ProfileData profile;
  final TextInputType? keyboardType;
  final bool optional;

  @override
  ConsumerState<_DraftField> createState() => _DraftFieldState();
}

class _DraftFieldState extends ConsumerState<_DraftField> {
  late final TextEditingController _c = TextEditingController(
    text:
        ref.read(profileDraftProvider).changes[widget.field] ??
        widget.profile.valueOf(widget.field),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final waiting = widget.profile.pendingFields.contains(widget.field);
    final label = fieldLabel(t, widget.field);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        JcfTextField(
          key: ValueKey('pf-field-${widget.field}'),
          label: widget.optional ? t.pfOptionalLabel(label) : label,
          controller: _c,
          enabled: !waiting,
          keyboardType: widget.keyboardType,
          textInputAction: TextInputAction.next,
          onChanged: (v) => ref
              .read(profileDraftProvider.notifier)
              .set(widget.field, v, widget.profile.valueOf(widget.field)),
        ),
        if (waiting) ...[
          const SizedBox(height: 4),
          Text(
            t.pfFieldWaiting,
            style: JcfText.meta.copyWith(color: JcfColors.warnInk),
          ),
        ],
      ],
    );
  }
}

class _EditFrame extends ConsumerWidget {
  const _EditFrame({required this.title, required this.builder});

  final String title;
  final List<Widget> Function(ProfileData profile) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(myProfileProvider);
    final signedIn = value.asData?.value != null;
    return ProfileScaffold(
      title: title,
      close: true,
      background: JcfColors.white,
      bottom: signedIn ? const _ReviewBottom() : null,
      body: ProfileAsync<ProfileData?>(
        value: value,
        onRetry: () => ref.invalidate(myProfileProvider),
        builder: (profile) => profile == null
            ? const ProfileSignIn()
            : ListView(
                padding: profilePadding(context),
                children: builder(profile),
              ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 20.2 Edit personal information
// ---------------------------------------------------------------------------

class PersonalInfoScreen extends ConsumerWidget {
  const PersonalInfoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    return _EditFrame(
      title: t.pfPersonalInfo,
      builder: (profile) => [
        _PhotoRow(profile: profile),
        const SizedBox(height: 14),
        _DraftField(field: 'full_name', profile: profile),
        const SizedBox(height: 12),
        _GenderField(profile: profile),
        const SizedBox(height: 12),
        _BirthDateField(profile: profile),
        const SizedBox(height: 12),
        _DraftField(field: 'profession', profile: profile),
        const SizedBox(height: 12),
        _DraftField(field: 'residence', profile: profile),
        const SizedBox(height: 12),
        _DraftField(field: 'hometown', profile: profile),
        const SizedBox(height: 12),
        _DraftField(field: 'country', profile: profile),
        const SizedBox(height: 14),
        JcfNote(child: Text(t.pfOfficeChecks)),
        const SizedBox(height: 10),
        JcfNote(
          key: const ValueKey('pf-office-only'),
          icon: Icons.lock_outline_rounded,
          child: Text(t.pfOfficeOnlyNote),
        ),
      ],
    );
  }
}

class _PhotoRow extends ConsumerWidget {
  const _PhotoRow({required this.profile});
  final ProfileData profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final photo = ref.watch(profileDraftProvider.select((d) => d.photo));
    final waiting = profile.pendingFields.contains(photoField);
    return JcfCard(
      flat: true,
      padding: const EdgeInsets.all(12),
      onTap: waiting
          ? null
          : () => showProfilePhotoSheet(context, ref, profile),
      child: Row(
        children: [
          ExcludeSemantics(
            child: ProfileAvatar(
              name: profile.fullName,
              photoUrl: profile.photoUrl,
              photo: photo,
              size: 52,
              border: false,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.pfPhoto, style: JcfText.title),
                Text(
                  waiting
                      ? t.pfFieldWaiting
                      : photo != null
                      ? t.pfNewPhotoInChanges
                      : t.pfPhotoOptional,
                  style: JcfText.meta,
                ),
              ],
            ),
          ),
          if (!waiting)
            Text(
              t.pfChange,
              key: const ValueKey('pf-photo-change'),
              style: JcfText.link.copyWith(fontSize: 14),
            ),
        ],
      ),
    );
  }
}

class _GenderField extends ConsumerWidget {
  const _GenderField({required this.profile});
  final ProfileData profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final draft = ref.watch(profileDraftProvider);
    final value = draft.changes['gender'] ?? profile.gender;
    final waiting = profile.pendingFields.contains('gender');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.pfGender,
          style: JcfText.small.copyWith(
            fontWeight: FontWeight.w600,
            color: JcfColors.ink900,
          ),
        ),
        const SizedBox(height: 6),
        IgnorePointer(
          ignoring: waiting,
          child: JcfSegmented<String>(
            key: const ValueKey('pf-gender'),
            segments: [('Female', t.pfFemale), ('Male', t.pfMale)],
            selected: value,
            onChanged: (v) => ref
                .read(profileDraftProvider.notifier)
                .set('gender', v, profile.gender),
          ),
        ),
        if (waiting)
          Text(
            t.pfFieldWaiting,
            style: JcfText.meta.copyWith(color: JcfColors.warnInk),
          ),
      ],
    );
  }
}

class _BirthDateField extends ConsumerWidget {
  const _BirthDateField({required this.profile});
  final ProfileData profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final value =
        ref.watch(
          profileDraftProvider.select((d) => d.changes['date_of_birth']),
        ) ??
        profile.dateOfBirth;
    final waiting = profile.pendingFields.contains('date_of_birth');
    final shown = displayValue(t, 'date_of_birth', value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.pfDateOfBirth,
          style: JcfText.small.copyWith(
            fontWeight: FontWeight.w600,
            color: JcfColors.ink900,
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          button: true,
          label: '${t.pfDateOfBirth}: $shown',
          excludeSemantics: true,
          child: Material(
            color: JcfColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(JcfRadii.md),
              side: const BorderSide(color: JcfColors.line, width: 1.5),
            ),
            child: InkWell(
              key: const ValueKey('pf-dob'),
              borderRadius: BorderRadius.circular(JcfRadii.md),
              onTap: waiting
                  ? null
                  : () async {
                      final now = DateTime.now();
                      final picked = await showDatePicker(
                        context: context,
                        initialDate:
                            DateTime.tryParse(value) ?? DateTime(now.year - 30),
                        firstDate: DateTime(1900),
                        lastDate: now,
                      );
                      if (picked == null) return;
                      ref
                          .read(profileDraftProvider.notifier)
                          .set(
                            'date_of_birth',
                            DateFormat('yyyy-MM-dd').format(picked),
                            profile.dateOfBirth,
                          );
                    },
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          shown,
                          style: JcfText.body.copyWith(color: JcfColors.ink900),
                        ),
                      ),
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 18,
                        color: Color(0xFF8A97B8),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (waiting)
          Text(
            t.pfFieldWaiting,
            style: JcfText.meta.copyWith(color: JcfColors.warnInk),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 20.4 Contact information
// ---------------------------------------------------------------------------

class ContactInfoScreen extends ConsumerWidget {
  const ContactInfoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    return _EditFrame(
      title: t.pfContactInfo,
      builder: (profile) => [
        _SignInEmail(profile: profile),
        const SizedBox(height: 14),
        _DraftField(
          field: 'phone',
          profile: profile,
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 4),
        Text(t.pfPhoneNote, style: JcfText.meta),
        if (ref.watch(profileRepositoryProvider).hasSecondPhone) ...[
          const SizedBox(height: 12),
          _DraftField(
            field: 'telephone',
            profile: profile,
            keyboardType: TextInputType.phone,
            optional: true,
          ),
        ],
        const SizedBox(height: 14),
        _LeaderSwitch(profile: profile),
      ],
    );
  }
}

class _SignInEmail extends ConsumerWidget {
  const _SignInEmail({required this.profile});
  final ProfileData profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final pendingNew = ref.watch(
      profileDraftProvider.select((d) => d.changes['email']),
    );
    final waiting = profile.pendingFields.contains('email');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: t.pfEmail,
            children: [
              TextSpan(
                text: '  ${t.pfSignInWithThis}',
                style: JcfText.meta.copyWith(fontWeight: FontWeight.w500),
              ),
            ],
          ),
          style: JcfText.small.copyWith(
            fontWeight: FontWeight.w600,
            color: JcfColors.ink900,
          ),
        ),
        const SizedBox(height: 6),
        JcfCard(
          flat: true,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text(
                profile.email.isEmpty ? t.pfNotGiven : profile.email,
                key: const ValueKey('pf-email-current'),
                style: JcfText.body.copyWith(color: JcfColors.ink900),
              ),
              if (profile.email.isNotEmpty)
                JcfBadge(label: t.pfVerified, tone: JcfTone.green),
            ],
          ),
        ),
        const SizedBox(height: 6),
        if (pendingNew != null)
          JcfNote(
            key: const ValueKey('pf-email-new'),
            icon: Icons.mark_email_read_outlined,
            child: Text(t.pfEmailConfirmedNote(pendingNew)),
          )
        else if (waiting)
          Text(
            t.pfFieldWaiting,
            style: JcfText.meta.copyWith(color: JcfColors.warnInk),
          )
        else if (ref.watch(profileRepositoryProvider).canChangeEmail) ...[
          Text(t.pfEmailCodeNote, style: JcfText.meta),
          const SizedBox(height: 6),
          JcfButton(
            key: const ValueKey('pf-email-change'),
            label: t.pfChangeEmail,
            variant: JcfButtonVariant.soft,
            size: JcfButtonSize.small,
            expand: false,
            onPressed: () => context.push('/profile/contact/email'),
          ),
        ],
      ],
    );
  }
}

class _LeaderSwitch extends ConsumerStatefulWidget {
  const _LeaderSwitch({required this.profile});
  final ProfileData profile;

  @override
  ConsumerState<_LeaderSwitch> createState() => _LeaderSwitchState();
}

class _LeaderSwitchState extends ConsumerState<_LeaderSwitch> {
  late bool _on = widget.profile.leaderMayContact;
  bool _busy = false;

  Future<void> _set(bool value) async {
    final t = AppLocalizations.of(context)!;
    setState(() {
      _on = value;
      _busy = true;
    });
    try {
      await ref.read(profileRepositoryProvider).setLeaderMayContact(value);
      ref.invalidate(myProfileProvider);
    } catch (error) {
      if (mounted) {
        setState(() => _on = !value);
        profileSnack(context, profileError(t, error));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return JcfCard(
      flat: true,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.pfLeaderContact, style: JcfText.title),
                Text(t.pfLeaderContactSub, style: JcfText.meta),
              ],
            ),
          ),
          const SizedBox(width: 10),
          JcfSwitch(
            key: const ValueKey('pf-leader-switch'),
            value: _on,
            semanticsLabel: t.pfLeaderContact,
            onChanged: _busy ? null : _set,
          ),
        ],
      ),
    );
  }
}

/// Changing the sign-in email (20.4, S-09): a code goes to the NEW address
/// first; once confirmed, the change joins the draft for the office.
class EmailChangeScreen extends ConsumerStatefulWidget {
  const EmailChangeScreen({super.key});

  @override
  ConsumerState<EmailChangeScreen> createState() => _EmailChangeScreenState();
}

class _EmailChangeScreenState extends ConsumerState<EmailChangeScreen> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  EmailCodeSent? _sent;
  String _sentTo = '';
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final t = AppLocalizations.of(context)!;
    final email = _email.text.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() => _error = t.pfErrInvalidEmail);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final sent = await ref
          .read(profileRepositoryProvider)
          .requestEmailCode(email);
      if (!mounted) return;
      setState(() {
        _sent = sent;
        _sentTo = email;
      });
    } catch (error) {
      if (mounted) setState(() => _error = profileError(t, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirm(ProfileData profile) async {
    final t = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final token = await ref
          .read(profileRepositoryProvider)
          .confirmEmailCode(_sentTo, _code.text.trim());
      ref
          .read(profileDraftProvider.notifier)
          .setVerifiedEmail(_sentTo, token, profile.email);
      if (!mounted) return;
      profileSnack(context, t.pfEmailConfirmed);
      context.pop();
    } catch (error) {
      if (mounted) setState(() => _error = profileError(t, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final profile = ref.watch(myProfileProvider).asData?.value;
    return ProfileScaffold(
      title: t.pfChangeEmail,
      background: JcfColors.white,
      fallback: '/profile/contact',
      body: profile == null
          ? const ProfileSignIn()
          : ListView(
              padding: profilePadding(context),
              children: [
                Text(t.pfEmailChangeIntro, style: JcfText.body),
                const SizedBox(height: 14),
                JcfTextField(
                  key: const ValueKey('pf-email-input'),
                  label: t.pfNewEmail,
                  controller: _email,
                  enabled: _sent == null && !_busy,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                ),
                if (_sent != null) ...[
                  const SizedBox(height: 12),
                  JcfNote(
                    icon: Icons.mail_outline_rounded,
                    child: Text(t.pfCodeSentTo(_sent!.maskedDestination)),
                  ),
                  const SizedBox(height: 12),
                  JcfTextField(
                    key: const ValueKey('pf-email-code'),
                    label: t.pfCode,
                    controller: _code,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _error!,
                      style: JcfText.small.copyWith(color: JcfColors.rose),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                if (_sent == null)
                  JcfButton(
                    key: const ValueKey('pf-email-send'),
                    label: t.pfSendCode,
                    loading: _busy,
                    onPressed: _busy ? null : _send,
                  )
                else ...[
                  JcfButton(
                    key: const ValueKey('pf-email-confirm'),
                    label: t.pfConfirmCode,
                    loading: _busy,
                    onPressed: _busy ? null : () => _confirm(profile),
                  ),
                  const SizedBox(height: 8),
                  JcfButton(
                    key: const ValueKey('pf-email-restart'),
                    label: t.pfUseAnotherEmail,
                    variant: JcfButtonVariant.ghost,
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                            _sent = null;
                            _code.clear();
                          }),
                  ),
                ],
              ],
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// 20.5 Select preferred centre
// ---------------------------------------------------------------------------

final _centreOptionsProvider = FutureProvider.autoDispose<List<Centre>>(
  (ref) async => (await ref.watch(centreRepositoryProvider).centres()).centres,
);

class PreferredCentreScreen extends ConsumerStatefulWidget {
  const PreferredCentreScreen({super.key});

  @override
  ConsumerState<PreferredCentreScreen> createState() =>
      _PreferredCentreScreenState();
}

class _PreferredCentreScreenState extends ConsumerState<PreferredCentreScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final profile = ref.watch(myProfileProvider);
    final centres = ref.watch(_centreOptionsProvider);
    final draft = ref.watch(profileDraftProvider);
    return ProfileScaffold(
      title: t.pfPreferredCentre,
      bottom: profile.asData?.value != null ? const _ReviewBottom() : null,
      body: ProfileAsync<ProfileData?>(
        value: profile,
        onRetry: () => ref.invalidate(myProfileProvider),
        builder: (p) {
          if (p == null) return const ProfileSignIn();
          final current = p.centreId ?? '';
          final selected = draft.changes[centreField] ?? current;
          final waiting = p.pendingFields.contains(centreField);
          void choose(String id, String label) => ref
              .read(profileDraftProvider.notifier)
              .set(centreField, id, current, label: label);
          return ProfileAsync<List<Centre>>(
            value: centres,
            onRetry: () => ref.invalidate(_centreOptionsProvider),
            builder: (list) {
              final q = _query.trim().toLowerCase();
              final shown = [
                for (final c in list)
                  if (q.isEmpty ||
                      c.name.toLowerCase().contains(q) ||
                      c.city.toLowerCase().contains(q) ||
                      c.area.toLowerCase().contains(q))
                    c,
              ];
              return ListView(
                padding: profilePadding(context),
                children: [
                  JcfTextField(
                    key: const ValueKey('pf-centre-search'),
                    hint: t.pfSearchCentres,
                    prefix: const Icon(
                      Icons.search_rounded,
                      color: Color(0xFF8A97B8),
                    ),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                  const SizedBox(height: 10),
                  if (waiting) ...[
                    JcfNote(
                      tone: JcfTone.orange,
                      child: Text(t.pfFieldWaiting),
                    ),
                    const SizedBox(height: 10),
                  ],
                  for (final c in shown) ...[
                    _CentreOption(
                      key: ValueKey('pf-centre-${c.id}'),
                      title: c.name,
                      sub: [
                        c.area,
                        c.city,
                      ].where((s) => s.isNotEmpty).join(', '),
                      selected: selected == c.id,
                      current: current == c.id,
                      onTap: waiting ? null : () => choose(c.id, c.name),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (shown.isEmpty) ...[
                    Text(t.pfNoCentresFound, style: JcfText.body),
                    const SizedBox(height: 10),
                  ],
                  _CentreOption(
                    key: const ValueKey('pf-centre-none'),
                    title: t.pfNoCentre,
                    sub: t.pfFollowOnline,
                    selected: selected.isEmpty,
                    current: current.isEmpty,
                    onTap: waiting ? null : () => choose('', t.pfNoCentre),
                  ),
                  const SizedBox(height: 12),
                  JcfNote(child: Text(t.pfCentreMoveNote)),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _CentreOption extends StatelessWidget {
  const _CentreOption({
    super.key,
    required this.title,
    required this.sub,
    required this.selected,
    required this.current,
    required this.onTap,
  });

  final String title;
  final String sub;
  final bool selected;
  final bool current;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: Material(
        color: selected ? JcfColors.sky50 : JcfColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: selected ? JcfColors.blue600 : JcfColors.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(title, style: JcfText.title),
                            if (current)
                              JcfBadge(label: t.pfCurrent, tone: JcfTone.blue),
                          ],
                        ),
                        if (sub.isNotEmpty) Text(sub, style: JcfText.meta),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ExcludeSemantics(
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected
                              ? JcfColors.blue600
                              : const Color(0xFFA9B6D3),
                          width: selected ? 7 : 2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 20.6 Submit profile changes
// ---------------------------------------------------------------------------

class ReviewChangesScreen extends ConsumerStatefulWidget {
  const ReviewChangesScreen({super.key});

  @override
  ConsumerState<ReviewChangesScreen> createState() =>
      _ReviewChangesScreenState();
}

class _ReviewChangesScreenState extends ConsumerState<ReviewChangesScreen> {
  late final TextEditingController _note = TextEditingController(
    text: ref.read(profileDraftProvider).note,
  );
  bool _sending = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final t = AppLocalizations.of(context)!;
    final notifier = ref.read(profileDraftProvider.notifier);
    notifier.setNote(_note.text);
    setState(() => _sending = true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .submit(ref.read(profileDraftProvider));
      notifier.clear();
      ref.invalidate(myProfileProvider);
      ref.invalidate(profileChangesProvider);
      if (!mounted) return;
      profileSnack(context, t.pfSent);
      context.pushReplacement('/profile/changes');
    } catch (error) {
      if (mounted) profileSnack(context, profileError(t, error));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final draft = ref.watch(profileDraftProvider);
    final profile = ref.watch(myProfileProvider).asData?.value;
    return ProfileScaffold(
      title: t.pfReviewChanges,
      bottom: draft.isEmpty || profile == null
          ? null
          : ProfileBottom(
              children: [
                JcfButton(
                  key: const ValueKey('pf-send'),
                  label: t.pfSendChanges(draft.count),
                  loading: _sending,
                  onPressed: _sending ? null : _send,
                ),
              ],
            ),
      body: profile == null
          ? const ProfileSignIn()
          : draft.isEmpty
          ? ProfileMessage(
              icon: Icons.edit_note_rounded,
              title: t.pfNoChangesTitle,
              body: t.pfNoChangesBody,
              actionLabel: t.pfBackToProfile,
              onAction: () => context.go('/profile'),
            )
          : ListView(
              padding: profilePadding(context),
              children: [
                Text(
                  t.pfReviewIntro,
                  style: JcfText.body.copyWith(color: JcfColors.ink700),
                ),
                const SizedBox(height: 12),
                for (final field in draft.fields) ...[
                  _DiffCard(
                    key: ValueKey('pf-diff-$field'),
                    label: fieldLabel(t, field),
                    before: displayValue(
                      t,
                      field,
                      field == photoField
                          ? ((profile.photoUrl ?? '').isEmpty ? '' : 'photo')
                          : profile.valueOf(field),
                      label: field == centreField ? profile.centreName : null,
                    ),
                    after: field == photoField
                        ? t.pfNewPhoto
                        : displayValue(
                            t,
                            field,
                            draft.changes[field]!,
                            label: draft.labels[field],
                          ),
                    onUndo: () =>
                        ref.read(profileDraftProvider.notifier).undo(field),
                    undoKey: ValueKey('pf-undo-$field'),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 4),
                JcfTextField(
                  key: const ValueKey('pf-note'),
                  label: t.pfOptionalLabel(t.pfNoteForOffice),
                  controller: _note,
                  maxLines: 3,
                  onChanged: (v) {
                    if (v.length > profileNoteMax) {
                      _note.text = v.substring(0, profileNoteMax);
                    }
                  },
                ),
              ],
            ),
    );
  }
}

class _DiffCard extends StatelessWidget {
  const _DiffCard({
    super.key,
    required this.label,
    required this.before,
    required this.after,
    required this.onUndo,
    required this.undoKey,
  });

  final String label;
  final String before;
  final String after;
  final VoidCallback onUndo;
  final Key undoKey;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return JcfCard(
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: ProfileEyebrow(label)),
              TextButton(
                key: undoKey,
                onPressed: onUndo,
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                child: Semantics(
                  label: t.pfUndoField(label),
                  excludeSemantics: true,
                  child: Text(
                    t.pfUndo,
                    style: JcfText.link.copyWith(fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
          Semantics(
            label: t.pfWasValue(before),
            excludeSemantics: true,
            child: Text(
              before,
              style: JcfText.small.copyWith(
                color: const Color(0xFF8A97B8),
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            after,
            style: JcfText.body.copyWith(
              fontWeight: FontWeight.w700,
              color: JcfColors.ink900,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 20.7 Changes awaiting approval
// ---------------------------------------------------------------------------

class ProfileChangesScreen extends ConsumerWidget {
  const ProfileChangesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final signedIn = ref.watch(myProfileProvider).asData?.value;
    final value = ref.watch(profileChangesProvider);
    return ProfileScaffold(
      title: t.pfChangesTitle,
      body: ProfileAsync<List<ChangeRequest>>(
        value: value,
        onRetry: () => ref.invalidate(profileChangesProvider),
        builder: (requests) {
          if (signedIn == null && requests.isEmpty) {
            return ref.watch(myProfileProvider).isLoading
                ? const Center(child: CircularProgressIndicator())
                : const ProfileSignIn();
          }
          if (requests.isEmpty) {
            return ProfileMessage(
              icon: Icons.inbox_outlined,
              title: t.pfNoRequestsTitle,
              body: t.pfNoRequestsBody,
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(profileChangesProvider),
            child: ListView(
              padding: profilePadding(context),
              children: [
                for (var i = 0; i < requests.length; i++) ...[
                  if (i == 1 ||
                      (i > 0 &&
                          !requests[i].isPending &&
                          requests[i - 1].isPending))
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 8),
                      child: ProfileEyebrow(t.pfEarlier),
                    ),
                  _RequestBlock(request: requests[i], profile: signedIn),
                  const SizedBox(height: 16),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RequestBlock extends ConsumerWidget {
  const _RequestBlock({required this.request, required this.profile});

  final ChangeRequest request;
  final ProfileData? profile;

  String _short(AppLocalizations t, ChangeItem c, bool before) {
    final value = before ? c.before : c.after;
    final label = before ? c.beforeLabel : c.afterLabel;
    return displayValue(t, c.field, value, label: label);
  }

  Future<void> _withdraw(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context)!;
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t.pfWithdrawTitle),
        content: Text(t.pfWithdrawBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(t.pfKeepIt),
          ),
          TextButton(
            key: const ValueKey('pf-withdraw-confirm'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(t.pfWithdraw),
          ),
        ],
      ),
    );
    if (sure != true || !context.mounted) return;
    try {
      await ref.read(profileRepositoryProvider).withdraw(request.id);
      ref.invalidate(profileChangesProvider);
      ref.invalidate(myProfileProvider);
      if (context.mounted) profileSnack(context, t.pfWithdrawn);
    } catch (error) {
      if (context.mounted) profileSnack(context, profileError(t, error));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final sent = DateFormat.MMMEd(t.localeName).format(request.createdAt);
    final declined = [
      for (final c in request.changes)
        if (c.status == ChangeStatus.declined) c,
    ];
    final photoDeclined = declined.any((c) => c.field == photoField);
    return Column(
      key: ValueKey('pf-request-${request.id}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (request.isPending)
          JcfNote(
            icon: Icons.schedule_rounded,
            tone: JcfTone.orange,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.pfSentOn(sent),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(t.pfShowsCurrentUntil),
              ],
            ),
          )
        else
          Text(t.pfSentOnPlain(sent), style: JcfText.meta),
        const SizedBox(height: 10),
        JcfCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(
            children: [
              for (var i = 0; i < request.changes.length; i++)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    border: i == request.changes.length - 1
                        ? null
                        : const Border(
                            bottom: BorderSide(color: Color(0xFFEEF3FB)),
                          ),
                  ),
                  child: MergeSemantics(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                fieldLabel(t, request.changes[i].field),
                                style: JcfText.body.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: JcfColors.ink900,
                                ),
                              ),
                              Text(
                                request.changes[i].field == photoField
                                    ? t.pfNewPhoto
                                    : t.pfBeforeAfter(
                                        _short(t, request.changes[i], true),
                                        _short(t, request.changes[i], false),
                                      ),
                                style: JcfText.meta,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        _StatusBadge(request.changes[i].status),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        for (final c in declined) ...[
          const SizedBox(height: 10),
          JcfNote(
            key: ValueKey('pf-declined-${request.id}-${c.field}'),
            tone: JcfTone.rose,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${t.pfNotApprovedField(fieldLabel(t, c.field))} ',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text: c.reason.isEmpty ? t.pfNoReasonGiven : c.reason,
                  ),
                ],
              ),
            ),
          ),
        ],
        if (photoDeclined && profile != null && profile!.photosEnabled) ...[
          const SizedBox(height: 10),
          JcfButton(
            key: const ValueKey('pf-new-photo'),
            label: t.pfSendNewPhoto,
            variant: JcfButtonVariant.soft,
            onPressed: () => showProfilePhotoSheet(context, ref, profile!),
          ),
        ],
        if (request.note.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(t.pfYourNote(request.note), style: JcfText.meta),
        ],
        if (request.isPending) ...[
          const SizedBox(height: 8),
          JcfButton(
            key: ValueKey('pf-withdraw-${request.id}'),
            label: t.pfWithdrawRequest,
            variant: JcfButtonVariant.ghost,
            onPressed: () => _withdraw(context, ref),
          ),
        ],
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge(this.status);
  final ChangeStatus status;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final (label, tone) = switch (status) {
      ChangeStatus.pending => (t.pfWaiting, JcfTone.orange),
      ChangeStatus.approved => (t.pfApproved, JcfTone.green),
      ChangeStatus.declined => (t.pfNotApproved, JcfTone.dark),
      ChangeStatus.withdrawn => (t.pfWithdrawnBadge, JcfTone.blue),
    };
    return JcfBadge(label: label, tone: tone);
  }
}
