import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../consultations/consultation_widgets.dart';
import '../events/event_reminders.dart' show eventClockProvider;
import 'guidance_models.dart';

/// Shared words of the guidance screens (design 12).

String guidanceKindLabel(AppLocalizations t, GuidanceKind kind) =>
    kind == GuidanceKind.prayer ? t.guideKindPrayer : t.guideKindGuidance;

(String, JcfTone) guidanceStatusBadge(
  AppLocalizations t,
  GuidanceStatus status,
) => switch (status) {
  GuidanceStatus.sent => (t.guideStatusSent, JcfTone.orange),
  GuidanceStatus.withMaster => (t.guideStatusWithMaster, JcfTone.blue),
  GuidanceStatus.answered => (t.guideStatusAnswered, JcfTone.green),
  GuidanceStatus.closed => (t.guideStatusClosed, JcfTone.dark),
  GuidanceStatus.withdrawn => (t.guideStatusWithdrawn, JcfTone.dark),
};

/// "Today" or "3 Dec".
String guidanceDay(
  AppLocalizations t,
  String locale,
  DateTime d,
  DateTime now,
) => DateUtils.isSameDay(d, now)
    ? t.guideToday
    : DateFormat.MMMd(locale).format(d);

/// "two weeks", "10 days".
String guidanceReplyTime(AppLocalizations t, int days) =>
    days >= 7 && days % 7 == 0
    ? t.guideReplyWeeks(days ~/ 7)
    : t.guideReplyTime(days);

/// One request in a list (12.1, 12.8).
class GuidanceRow extends StatelessWidget {
  const GuidanceRow({super.key, required this.request, required this.now});

  final GuidanceRequest request;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final r = request;
    final (status, tone) = guidanceStatusBadge(t, r.status);
    return JcfCard(
      key: ValueKey('guidance-${r.id}'),
      padding: const EdgeInsets.all(14),
      onTap: () => context.push('/guidance/${r.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (r.unreadReplies > 0)
                JcfBadge(label: t.guideNewReply, tone: JcfTone.green, dot: true)
              else
                JcfBadge(label: status, tone: tone),
              Text(
                t.guideSentDate(guidanceDay(t, locale, r.createdAt, now)),
                style: JcfText.meta,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(r.title, style: JcfText.title.copyWith(fontSize: 16)),
          const SizedBox(height: 2),
          Text(
            [
              guidanceKindLabel(t, r.kind),
              if (r.reference.isNotEmpty) r.reference,
            ].join(' · '),
            style: JcfText.meta,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 12.1 Guidance requests home
// ---------------------------------------------------------------------------

class GuidanceHomeScreen extends ConsumerWidget {
  const GuidanceHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) {
      return ConsultSignInFirst(
        title: t.guideTitle,
        message: t.guideSignInTitle,
        body: t.guideSignInBody,
      );
    }
    final async = ref.watch(guidanceListProvider(null));
    final now = ref.watch(eventClockProvider)();
    final requests = async.asData?.value.requests;
    return SessionScaffold(
      title: t.guideTitle,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(guidanceListProvider(null)),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          children: [
            Text(t.guideIntro, style: JcfText.body),
            const SizedBox(height: 16),
            JcfButton(
              key: const ValueKey('guide-write'),
              label: t.guideWrite,
              icon: Icons.edit_rounded,
              onPressed: () => context.push('/guidance/new'),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    t.guideYourRequests.toUpperCase(),
                    style: JcfText.eyebrow,
                  ),
                ),
                if (requests != null && requests.isNotEmpty)
                  TextButton(
                    key: const ValueKey('guide-see-all'),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: () => context.push('/guidance/mine'),
                    child: Text('${t.guideSeeAll} ›'),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            if (requests == null)
              async.hasError
                  ? SessionMessage(
                      icon: Icons.wifi_off_rounded,
                      title: t.guideLoadError,
                      actionLabel: t.learnRetryLoad,
                      onAction: () =>
                          ref.invalidate(guidanceListProvider(null)),
                    )
                  : const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    )
            else if (requests.isEmpty)
              SessionMessage(
                icon: Icons.mail_outline_rounded,
                title: t.guideEmpty,
              )
            else
              for (final r in requests.take(3)) ...[
                GuidanceRow(request: r, now: now),
                const SizedBox(height: 10),
              ],
            const SizedBox(height: 10),
            JcfNote(
              icon: Icons.lock_outline_rounded,
              child: Text(t.guidePrivacy, style: JcfText.small),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 12.8 My guidance requests
// ---------------------------------------------------------------------------

class MyGuidanceScreen extends ConsumerStatefulWidget {
  const MyGuidanceScreen({super.key});

  @override
  ConsumerState<MyGuidanceScreen> createState() => _MyGuidanceScreenState();
}

class _MyGuidanceScreenState extends ConsumerState<MyGuidanceScreen> {
  GuidanceFilter _filter = GuidanceFilter.open;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) {
      return ConsultSignInFirst(
        title: t.guideMyTitle,
        message: t.guideSignInTitle,
        body: t.guideSignInBody,
      );
    }
    final async = ref.watch(guidanceListProvider(_filter));
    final now = ref.watch(eventClockProvider)();
    final page = async.asData?.value;
    final openCount =
        ref
            .watch(guidanceListProvider(GuidanceFilter.open))
            .asData
            ?.value
            .openCount ??
        page?.openCount ??
        0;
    return SessionScaffold(
      title: t.guideMyTitle,
      bottom: BottomAction(
        child: JcfButton(
          label: t.guideWrite,
          icon: Icons.edit_rounded,
          variant: JcfButtonVariant.outline,
          onPressed: () => context.push('/guidance/new'),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(guidanceListProvider(_filter)),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (f, label) in [
                  (GuidanceFilter.open, t.guideOpenCount(openCount)),
                  (GuidanceFilter.answered, t.guideAnsweredTab),
                  (GuidanceFilter.closed, t.guideClosedTab),
                ])
                  JcfChip(
                    key: ValueKey('guide-tab-${f.name}'),
                    label: label,
                    selected: _filter == f,
                    onTap: () => setState(() => _filter = f),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (page == null)
              async.hasError
                  ? SessionMessage(
                      icon: Icons.wifi_off_rounded,
                      title: t.guideLoadError,
                      actionLabel: t.learnRetryLoad,
                      onAction: () =>
                          ref.invalidate(guidanceListProvider(_filter)),
                    )
                  : const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    )
            else if (page.requests.isEmpty)
              SessionMessage(
                icon: Icons.mail_outline_rounded,
                title: switch (_filter) {
                  GuidanceFilter.open => t.guideNoOpen,
                  GuidanceFilter.answered => t.guideNoAnswered,
                  GuidanceFilter.closed => t.guideNoClosed,
                },
              )
            else
              for (final r in page.requests) ...[
                GuidanceRow(request: r, now: now),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }
}
