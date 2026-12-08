import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../l10n/app_localizations.dart';
import '../donations/give_widgets.dart' show CosmicPanel;
import '../programs/registration_services.dart'
    show cardBrightnessProvider, CardBrightness;
import 'profile_models.dart';
import 'profile_widgets.dart';

const _logoAsset = 'assets/images/splash/splash_brand_logo.png';

// ---------------------------------------------------------------------------
// 20.8 Membership / student status
// ---------------------------------------------------------------------------

class MembershipStatusScreen extends ConsumerWidget {
  const MembershipStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final value = ref.watch(myProfileProvider);
    return ProfileScaffold(
      title: t.pfStatusTitle,
      body: ProfileAsync<ProfileData?>(
        value: value,
        onRetry: () => ref.invalidate(myProfileProvider),
        builder: (p) {
          if (p == null) return const ProfileSignIn();
          final since = p.onRecordSince == null
              ? null
              : DateFormat.yMMMM(t.localeName).format(p.onRecordSince!);
          final s = p.student;
          return ListView(
            padding: profilePadding(context),
            children: [
              if (p.isMember)
                _StatusCard(
                  key: const ValueKey('pf-status-member'),
                  title: t.memberChip,
                  badge: p.isActive ? t.pfActive : t.pfInactive,
                  badgeTone: p.isActive ? JcfTone.green : JcfTone.dark,
                  sub: [
                    if (p.centreName.isNotEmpty) p.centreName,
                    if (since != null) t.pfOnRecordSince(since),
                  ].join(' · '),
                  opens: [t.pfMemberOpens1, t.pfMemberOpens2, t.pfMemberOpens3],
                ),
              if (p.isMember && p.isStudent) const SizedBox(height: 12),
              if (p.isStudent)
                _StatusCard(
                  key: const ValueKey('pf-status-student'),
                  title: t.studentChip,
                  badge: s?.levelNumber == null
                      ? t.studentChip
                      : t.pfLevel(s!.levelNumber!),
                  badgeTone: JcfTone.purple,
                  sub: s == null || s.levelTitle.isEmpty
                      ? ''
                      : t.pfLevelProgress(
                          s.levelTitle,
                          s.lessonsDone,
                          s.lessonsTotal,
                        ),
                  progress: s != null && s.lessonsTotal > 0 ? s.progress : null,
                  opens: [
                    s?.levelNumber == null
                        ? t.pfStudentOpens1Plain
                        : t.pfStudentOpens1(s!.levelNumber!),
                    t.pfStudentOpens2,
                  ],
                ),
              if (!p.isMember && !p.isStudent)
                JcfNote(child: Text(t.pfNoStatusBody)),
              const SizedBox(height: 20),
              Text(t.pfStatusSetByOffice, style: JcfText.meta),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  key: const ValueKey('pf-contact-centre'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: () => context.push(
                    p.centreId == null ? '/centres' : '/centres/${p.centreId}',
                  ),
                  child: Text(
                    t.pfContactYourCentre,
                    style: JcfText.link.copyWith(fontSize: 14),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    super.key,
    required this.title,
    required this.badge,
    required this.badgeTone,
    required this.sub,
    required this.opens,
    this.progress,
  });

  final String title;
  final String badge;
  final JcfTone badgeTone;
  final String sub;
  final List<String> opens;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return JcfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(title, style: JcfText.title),
              JcfBadge(label: badge, tone: badgeTone),
            ],
          ),
          if (sub.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(sub, style: JcfText.small),
          ],
          if (progress != null) ...[
            const SizedBox(height: 8),
            JcfProgressBar(value: progress!, height: 8, semanticsLabel: sub),
          ],
          const SizedBox(height: 8),
          const Divider(height: 1, color: Color(0xFFEEF3FB)),
          const SizedBox(height: 8),
          Semantics(
            header: true,
            child: Text(t.pfWhatItOpens, style: JcfText.meta),
          ),
          const SizedBox(height: 4),
          for (final line in opens)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_rounded,
                    size: 16,
                    color: JcfColors.green,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      line,
                      style: JcfText.small.copyWith(color: JcfColors.ink700),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 20.9 Digital membership card
// ---------------------------------------------------------------------------

String _cardSubtitle(AppLocalizations t, MembershipCard c) => [
  if (c.centre.isNotEmpty) c.centre,
  if (c.isStudent)
    c.student?.levelNumber == null
        ? t.studentChip
        : t.pfStudentLevelLong(c.student!.levelNumber!),
].join(' · ');

class MembershipCardScreen extends ConsumerWidget {
  const MembershipCardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final value = ref.watch(membershipCardProvider);
    return ProfileScaffold(
      title: t.membershipCardTitle,
      body: ProfileAsync<CardView?>(
        value: value,
        onRetry: () => ref.invalidate(membershipCardProvider),
        builder: (view) {
          if (view == null) return const ProfileSignIn();
          final c = view.card;
          final updated = c.updatedAt == null
              ? '—'
              : '${DateFormat.MMMEd(t.localeName).format(c.updatedAt!)}, ${DateFormat.jm(t.localeName).format(c.updatedAt!)}';
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(membershipCardProvider),
            child: ListView(
              padding: profilePadding(context),
              children: [
                if (view.offline) ...[
                  JcfNote(
                    key: const ValueKey('pf-card-offline'),
                    icon: Icons.cloud_off_rounded,
                    tone: JcfTone.orange,
                    child: Text(t.pfCardOfflineNote(updated)),
                  ),
                  const SizedBox(height: 12),
                ],
                MembershipCardFace(card: c),
                const SizedBox(height: 14),
                if (c.active && c.qr.isNotEmpty)
                  JcfButton(
                    key: const ValueKey('pf-show-qr'),
                    label: t.pfShowQr,
                    icon: Icons.qr_code_2_rounded,
                    onPressed: () => context.push('/profile/card/qr'),
                  )
                else
                  JcfNote(
                    tone: JcfTone.orange,
                    child: Text(c.active ? t.pfQrStopped : t.pfCardInactive),
                  ),
                const SizedBox(height: 14),
                JcfCard(
                  flat: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
                  ),
                  child: Column(
                    children: [
                      ProfileInfoRow(
                        label: t.pfStatus,
                        value: c.active ? t.pfActive : t.pfInactive,
                        valueColor: c.active
                            ? JcfColors.greenInk
                            : JcfColors.rose,
                      ),
                      ProfileInfoRow(label: t.pfLastUpdated, value: updated),
                      ProfileInfoRow(
                        label: t.pfOffline,
                        value: t.pfSavedOnPhone,
                        last: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(t.pfCardValidNote, style: JcfText.meta),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The card itself: cosmic, credit-card shaped (20.9).
class MembershipCardFace extends StatelessWidget {
  const MembershipCardFace({super.key, required this.card});
  final MembershipCard card;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final sub = _cardSubtitle(t, card);
    final number = card.membershipNumber ?? t.pfNumberOnItsWay;
    return Semantics(
      container: true,
      label: [
        t.membershipCardTitle,
        card.fullName,
        sub,
        number,
      ].where((s) => s.isNotEmpty).join('. '),
      excludeSemantics: true,
      child: CosmicPanel(
        radius: BorderRadius.circular(24),
        padding: const EdgeInsets.all(18),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 190),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Image.asset(
                    _logoAsset,
                    height: 30,
                    errorBuilder: (_, _, _) => const SizedBox(height: 30),
                  ),
                  const Spacer(),
                  Text(
                    (card.isMember ? t.memberChip : t.studentChip)
                        .toUpperCase(),
                    style: JcfText.meta.copyWith(
                      color: const Color(0xFFC9D4F2),
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 56),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  ProfileAvatar(
                    name: card.fullName,
                    photo: card.photo,
                    size: 58,
                    square: true,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          card.fullName,
                          style: JcfText.h3.copyWith(
                            color: JcfColors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (sub.isNotEmpty)
                          Text(
                            sub,
                            style: JcfText.meta.copyWith(
                              color: const Color(0xFFDCE6FF),
                            ),
                          ),
                        const SizedBox(height: 4),
                        Text(
                          number,
                          key: const ValueKey('pf-card-number'),
                          style: JcfText.meta.copyWith(
                            color: const Color(0xFFC9D4F2),
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _qr(AppLocalizations t, MembershipCard c, double size) => Semantics(
  image: true,
  label: t.pfQrLabel(c.fullName),
  excludeSemantics: true,
  child: Container(
    width: size,
    height: size,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: JcfColors.white,
      border: Border.all(color: JcfColors.line),
      borderRadius: BorderRadius.circular(20),
    ),
    child: QrImageView(
      key: const ValueKey('pf-qr'),
      data: c.qr,
      padding: EdgeInsets.zero,
      eyeStyle: const QrEyeStyle(
        eyeShape: QrEyeShape.square,
        color: JcfColors.ink900,
      ),
      dataModuleStyle: const QrDataModuleStyle(
        dataModuleShape: QrDataModuleShape.square,
        color: JcfColors.ink900,
      ),
    ),
  ),
);

double _qrSize(BuildContext context, double max) =>
    (MediaQuery.sizeOf(context).width - 64).clamp(160.0, max);

// ---------------------------------------------------------------------------
// 20.10 Membership QR code
// ---------------------------------------------------------------------------

class MembershipQrScreen extends ConsumerStatefulWidget {
  const MembershipQrScreen({super.key});

  @override
  ConsumerState<MembershipQrScreen> createState() => _MembershipQrScreenState();
}

class _MembershipQrScreenState extends ConsumerState<MembershipQrScreen> {
  bool _busy = false;

  Future<void> _reissue() async {
    final t = AppLocalizations.of(context)!;
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t.pfNewCodeTitle),
        content: Text(t.pfNewCodeBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(t.pfCancel),
          ),
          TextButton(
            key: const ValueKey('pf-new-code-confirm'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(t.pfGetNewCode),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(profileRepositoryProvider).reissueCard();
      ref.invalidate(membershipCardProvider);
      if (mounted) profileSnack(context, t.pfNewCodeDone);
    } catch (error) {
      if (mounted) profileSnack(context, profileError(t, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final value = ref.watch(membershipCardProvider);
    return ProfileScaffold(
      title: t.pfQrTitle,
      background: JcfColors.white,
      fallback: '/profile/card',
      body: ProfileAsync<CardView?>(
        value: value,
        onRetry: () => ref.invalidate(membershipCardProvider),
        builder: (view) {
          if (view == null) return const ProfileSignIn();
          final c = view.card;
          if (!c.active || c.qr.isEmpty) {
            return ProfileMessage(
              icon: Icons.qr_code_2_rounded,
              title: t.pfQrUnavailable,
              body: c.active ? t.pfQrStopped : t.pfCardInactive,
            );
          }
          return ListView(
            padding: profilePadding(context, top: 12),
            children: [
              Center(child: _qr(t, c, _qrSize(context, 236))),
              const SizedBox(height: 12),
              Text(
                c.fullName,
                textAlign: TextAlign.center,
                style: JcfText.h2.copyWith(fontWeight: FontWeight.w800),
              ),
              if (c.membershipNumber != null)
                Text(
                  c.membershipNumber!,
                  textAlign: TextAlign.center,
                  style: JcfText.meta.copyWith(letterSpacing: 1),
                ),
              const SizedBox(height: 12),
              JcfButton(
                key: const ValueKey('pf-full-screen'),
                label: t.pfFullScreen,
                icon: Icons.fullscreen_rounded,
                variant: JcfButtonVariant.soft,
                onPressed: () => context.push('/profile/card/full'),
              ),
              const SizedBox(height: 12),
              JcfCard(
                flat: true,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProfileEyebrow(t.pfUseItFor),
                    const SizedBox(height: 6),
                    for (final line in [t.pfUse1, t.pfUse2, t.pfUse3])
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 16,
                              color: JcfColors.blue600,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                line,
                                style: JcfText.small.copyWith(
                                  color: JcfColors.ink700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(t.pfDontPost, style: JcfText.meta),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  key: const ValueKey('pf-new-code'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: _busy || view.offline ? null : _reissue,
                  child: Text(
                    t.pfGetNewCode,
                    style: JcfText.link.copyWith(fontSize: 14),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 20.11 Full-screen QR card
// ---------------------------------------------------------------------------

class FullScreenQrScreen extends ConsumerStatefulWidget {
  const FullScreenQrScreen({super.key});

  @override
  ConsumerState<FullScreenQrScreen> createState() => _FullScreenQrScreenState();
}

class _FullScreenQrScreenState extends ConsumerState<FullScreenQrScreen> {
  // Read once: the provider may be gone by dispose.
  late final CardBrightness _brightness = ref.read(cardBrightnessProvider);

  @override
  void initState() {
    super.initState();
    _brightness.raise();
  }

  @override
  void dispose() {
    _brightness.restore();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final view = ref.watch(membershipCardProvider).asData?.value;
    final c = view?.card;
    final level = c?.student?.levelNumber;
    return Scaffold(
      backgroundColor: JcfColors.ink900,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Row(
              children: [
                JcfIconButton(
                  key: const ValueKey('pf-full-close'),
                  icon: Icons.close_rounded,
                  tooltip: t.pfClose,
                  onDark: true,
                  onPressed: () => context.canPop()
                      ? context.pop()
                      : context.go('/profile/card'),
                ),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.wb_sunny_outlined,
                        size: 16,
                        color: JcfColors.white,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          t.pfBrightnessRaised,
                          key: const ValueKey('pf-brightness'),
                          style: JcfText.meta.copyWith(color: JcfColors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
            const SizedBox(height: 20),
            if (c == null || c.qr.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  c == null ? t.pfLoadError : t.pfQrUnavailable,
                  textAlign: TextAlign.center,
                  style: JcfText.body.copyWith(color: JcfColors.white),
                ),
              )
            else
              Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: JcfColors.white,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Column(
                  children: [
                    CosmicPanel(
                      radius: BorderRadius.zero,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                      child: Row(
                        children: [
                          Image.asset(
                            _logoAsset,
                            width: 40,
                            height: 40,
                            errorBuilder: (_, _, _) =>
                                const SizedBox(width: 40),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.membershipCardTitle.toUpperCase(),
                                  style: JcfText.eyebrow.copyWith(
                                    color: const Color(0xFFC9D4F2),
                                    fontSize: 10,
                                  ),
                                ),
                                Text(
                                  t.pfFoundationName,
                                  style: JcfText.title.copyWith(
                                    color: JcfColors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        children: [
                          _qr(t, c, _qrSize(context, 250)),
                          const SizedBox(height: 12),
                          Text(
                            c.fullName,
                            textAlign: TextAlign.center,
                            style: JcfText.h2.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              if (c.isMember)
                                JcfBadge(
                                  label: t.memberChip,
                                  tone: JcfTone.green,
                                ),
                              if (c.isStudent)
                                JcfBadge(
                                  label: level == null
                                      ? t.studentChip
                                      : t.pfStudentLevel(level),
                                  tone: JcfTone.purple,
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            [
                              c.membershipNumber ?? '',
                              c.centre,
                            ].where((s) => s.isNotEmpty).join(' · '),
                            textAlign: TextAlign.center,
                            style: JcfText.meta.copyWith(letterSpacing: 1),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            Text(
              t.pfWorksOfflineHold,
              textAlign: TextAlign.center,
              style: JcfText.meta.copyWith(color: JcfColors.sky300),
            ),
          ],
        ),
      ),
    );
  }
}
