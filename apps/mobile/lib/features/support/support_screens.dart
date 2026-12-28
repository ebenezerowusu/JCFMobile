import 'dart:io' show Platform;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/config.dart';
import '../../core/states/app_states.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../settings/settings_widgets.dart';
import 'support_models.dart';

String faqCategoryLabel(AppLocalizations t, String key) => switch (key) {
  'account' => t.faqCatAccount,
  'payments' => t.faqCatPayments,
  'practice' => t.faqCatPractice,
  'learning' => t.faqCatLearning,
  'programmes' => t.faqCatProgrammes,
  'app' => t.faqCatApp,
  _ => t.faqCatOther,
};

String problemCategoryLabel(AppLocalizations t, String key) => switch (key) {
  'broken' => t.rpCatBroken,
  'payment' => t.rpCatPayment,
  'content' => t.rpCatContent,
  _ => t.rpCatOther,
};

// ---------------------------------------------------------------------------
// 22.18 Help & support
// ---------------------------------------------------------------------------

/// Help & support (22.18): search, then FAQ, your centre, email, report a
/// problem and terms. Reachable from Settings and from every error state.
class HelpScreen extends ConsumerStatefulWidget {
  const HelpScreen({super.key});

  @override
  ConsumerState<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends ConsumerState<HelpScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open([String q = '']) => context.push(
    q.trim().isEmpty
        ? '/settings/help/faq'
        : Uri(
            path: '/settings/help/faq',
            queryParameters: {'q': q.trim()},
          ).toString(),
  );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final info = ref.watch(supportInfoProvider).asData?.value;
    final signedIn = ref.watch(isLoggedInProvider);
    Widget row(
      Key key,
      IconData icon,
      JcfTone tone,
      String title,
      String sub,
      VoidCallback onTap,
    ) => JcfListRow(
      key: key,
      leading: JcfIconTile(icon: icon, tone: tone, size: 40, rounded: true),
      title: title,
      subtitle: sub,
      showChevron: true,
      onTap: onTap,
    );
    return SettingsScaffold(
      title: t.helpTitle,
      children: [
        const SizedBox(height: 8),
        JcfTextField(
          key: const ValueKey('help-search'),
          hint: t.helpSearchHint,
          controller: _search,
          prefix: const Icon(Icons.search_rounded),
          textInputAction: TextInputAction.search,
          onSubmitted: _open,
        ),
        const SizedBox(height: 12),
        JcfCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              row(
                const ValueKey('help-faq'),
                Icons.help_outline_rounded,
                JcfTone.blue,
                t.helpFaq,
                t.helpFaqSub,
                _open,
              ),
              if (info?.centre != null)
                row(
                  const ValueKey('help-centre'),
                  Icons.place_outlined,
                  JcfTone.teal,
                  t.stContactYourCentre,
                  [
                    info!.centre!.name,
                    if (info.centre!.phone.isNotEmpty) info.centre!.phone,
                  ].join(' · '),
                  () => context.push('/centres/${info.centre!.id}'),
                ),
              row(
                const ValueKey('help-contact'),
                Icons.mail_outline_rounded,
                JcfTone.purple,
                t.helpContactFoundation,
                t.helpContactFoundationSub,
                () => context.push('/settings/support'),
              ),
              row(
                const ValueKey('help-report'),
                Icons.flag_outlined,
                JcfTone.rose,
                t.stateReportProblem,
                t.helpReportSub,
                () => context.push(reportProblemRoute(screen: 'settings/help')),
              ),
              if (signedIn)
                row(
                  const ValueKey('help-my-reports'),
                  Icons.inbox_outlined,
                  JcfTone.orange,
                  t.helpMyReports,
                  t.helpMyReportsSub,
                  () => context.push('/settings/help/reports'),
                ),
              row(
                const ValueKey('help-terms'),
                Icons.shield_outlined,
                JcfTone.gold,
                t.helpTerms,
                t.helpTermsSub,
                () => context.push('/legal/privacy'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          appVersion.isEmpty
              ? t.stFoundationName
              : (appBuildNumber.isEmpty
                    ? t.stVersionLabel(appVersion)
                    : t.stVersionBuildLabel(appVersion, appBuildNumber)),
          textAlign: TextAlign.center,
          style: JcfText.meta,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 22.19 FAQ
// ---------------------------------------------------------------------------

/// Frequently asked questions (22.19): from the server in the reader's
/// language (English when not translated yet, and it says so), filtered
/// by category and search, each answer with "Was this helpful?".
class FaqScreen extends ConsumerStatefulWidget {
  const FaqScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  ConsumerState<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends ConsumerState<FaqScreen> {
  late final _search = TextEditingController(text: widget.initialQuery);
  late String _query = widget.initialQuery;
  String? _category;
  String? _open;
  final _answered = <String>{};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _helpful(FaqEntry e, bool yes) async {
    setState(() => _answered.add(e.id));
    try {
      await ref.read(supportRepositoryProvider).faqHelpful(e.id, yes);
    } catch (_) {
      // A vote that doesn't arrive isn't worth an error.
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(faqProvider((_query, _category)));
    return SettingsScaffold(
      title: t.faqTitle,
      children: [
        const SizedBox(height: 8),
        JcfTextField(
          key: const ValueKey('faq-search'),
          hint: t.helpSearchHint,
          controller: _search,
          prefix: const Icon(Icons.search_rounded),
          textInputAction: TextInputAction.search,
          onSubmitted: (v) => setState(() => _query = v.trim()),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: JcfChip(
                  label: t.faqAll,
                  selected: _category == null,
                  onTap: () => setState(() => _category = null),
                ),
              ),
              for (final c in faqCategories)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: JcfChip(
                    key: ValueKey('faq-cat-$c'),
                    label: faqCategoryLabel(t, c),
                    selected: _category == c,
                    onTap: () =>
                        setState(() => _category = _category == c ? null : c),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...async.when(
          loading: () => [const AppLoadingState(rows: 4)],
          error: (_, _) => [
            AppErrorState(
              screen: 'settings/help/faq',
              onRetry: () => ref.invalidate(faqProvider((_query, _category))),
            ),
          ],
          data: (page) => [
            if (page.fallback) ...[
              JcfNote(
                icon: Icons.translate_rounded,
                tone: JcfTone.gold,
                child: Text(t.faqEnglishOnly),
              ),
              const SizedBox(height: 10),
            ],
            if (page.entries.isEmpty)
              AppEmptyState(
                icon: Icons.search_off_rounded,
                title: _query.isEmpty ? t.faqEmptyTitle : t.faqNoMatchTitle,
                body: t.faqEmptyBody,
                actionLabel: t.stateReportProblem,
                onAction: () => context.push(
                  reportProblemRoute(screen: 'settings/help/faq'),
                ),
              ),
            for (final e in page.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _FaqCard(
                  entry: e,
                  open: _open == e.id,
                  answered: _answered.contains(e.id),
                  onToggle: () =>
                      setState(() => _open = _open == e.id ? null : e.id),
                  onHelpful: (yes) => _helpful(e, yes),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _FaqCard extends StatelessWidget {
  const _FaqCard({
    required this.entry,
    required this.open,
    required this.answered,
    required this.onToggle,
    required this.onHelpful,
  });

  final FaqEntry entry;
  final bool open;
  final bool answered;
  final VoidCallback onToggle;
  final ValueChanged<bool> onHelpful;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return JcfCard(
      key: ValueKey('faq-${entry.id}'),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: open,
            child: InkWell(
              onTap: onToggle,
              borderRadius: BorderRadius.circular(JcfRadii.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(entry.question, style: JcfText.title),
                      ),
                      Icon(
                        open
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        color: JcfColors.ink400,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (open)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.answer, style: JcfText.body),
                  const SizedBox(height: 6),
                  if (answered)
                    Text(t.faqThanks, style: JcfText.meta)
                  else
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(t.faqHelpful, style: JcfText.meta),
                        TextButton(
                          key: ValueKey('faq-yes-${entry.id}'),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 48),
                          ),
                          onPressed: () => onHelpful(true),
                          child: Text(t.faqYes),
                        ),
                        TextButton(
                          key: ValueKey('faq-no-${entry.id}'),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 48),
                          ),
                          onPressed: () => onHelpful(false),
                          child: Text(t.faqNo),
                        ),
                      ],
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
// 22.20 Report a problem
// ---------------------------------------------------------------------------

/// The phone's system for a report's context. A seam for tests.
final reportDeviceProvider = Provider<(String, String)>((ref) {
  try {
    return (Platform.operatingSystem, Platform.operatingSystemVersion);
  } catch (_) {
    return ('', '');
  }
});

/// Report a problem (22.20): what went wrong, the details, an optional
/// screenshot (only one the person picks), and — on by default, and said
/// plainly — the app version and the screen it came from. Nothing personal
/// is added without asking (D-325).
class ReportProblemScreen extends ConsumerStatefulWidget {
  const ReportProblemScreen({super.key, this.screen = ''});

  /// Where the report came from ("learn/continue"), sent only with the
  /// switch on.
  final String screen;

  @override
  ConsumerState<ReportProblemScreen> createState() =>
      _ReportProblemScreenState();
}

class _ReportProblemScreenState extends ConsumerState<ReportProblemScreen> {
  final _details = TextEditingController();
  ProblemCategory? _category;
  bool _includeContext = true;
  Uint8List? _screenshot;
  bool _sending = false;
  String? _error;
  ProblemReport? _sent;

  @override
  void initState() {
    super.initState();
    _details.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _attach() async {
    final bytes = await ref.read(screenshotPickerProvider).pick();
    if (bytes != null && mounted) setState(() => _screenshot = bytes);
  }

  Future<void> _send() async {
    final t = AppLocalizations.of(context)!;
    final text = _details.text.trim();
    if (_category == null) {
      setState(() => _error = t.rpErrCategory);
      return;
    }
    if (text.isEmpty) {
      setState(() => _error = t.rpErrDetails);
      return;
    }
    setState(() {
      _error = null;
      _sending = true;
    });
    final device = ref.read(reportDeviceProvider);
    try {
      final report = await ref
          .read(supportRepositoryProvider)
          .report(
            ProblemReportDraft(
              category: _category!,
              details: text,
              screenshot: _screenshot,
              context: _includeContext
                  ? ReportContext(
                      appVersion: [
                        appVersion,
                        if (appBuildNumber.isNotEmpty) '($appBuildNumber)',
                      ].where((s) => s.isNotEmpty).join(' '),
                      platform: device.$1,
                      osVersion: device.$2,
                      locale: Localizations.localeOf(context).toLanguageTag(),
                      screen: widget.screen,
                    )
                  : null,
            ),
          );
      if (mounted) setState(() => _sent = report);
    } on SupportRejected catch (e) {
      if (!mounted) return;
      setState(
        () => _error = switch (e.code) {
          'details_too_long' => t.rpErrTooLong,
          'invalid_screenshot' => t.rpErrScreenshot,
          'screenshots_off' => t.rpErrScreenshotsOff,
          _ => t.pfErrGeneric,
        },
      );
    } catch (_) {
      if (mounted) setState(() => _error = t.rpErrSend);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final sent = _sent;
    if (sent != null) {
      return SettingsScaffold(
        title: t.stateReportProblem,
        children: [
          const SizedBox(height: 24),
          AppSuccessState(
            title: t.rpSentTitle,
            subtitle: t.rpSentBody,
            details: [
              if (sent.reference.isNotEmpty) (t.stateReference, sent.reference),
            ],
            actionLabel: t.stDone,
            onAction: () => context.pop(),
          ),
        ],
      );
    }
    final length = _details.text.length;
    return SettingsScaffold(
      title: t.stateReportProblem,
      // The error sits by the button, so it is seen wherever the list is.
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null) ...[
            Semantics(
              liveRegion: true,
              child: JcfNote(
                key: const ValueKey('rp-error'),
                icon: Icons.error_outline_rounded,
                tone: JcfTone.rose,
                child: Text(_error!),
              ),
            ),
            const SizedBox(height: 8),
          ],
          JcfButton(
            key: const ValueKey('rp-send'),
            label: t.rpSend,
            loading: _sending,
            onPressed: _send,
          ),
        ],
      ),
      children: [
        const SizedBox(height: 8),
        Semantics(
          header: true,
          child: Text(t.rpWhatWentWrong, style: JcfText.title),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in ProblemCategory.values)
              JcfChip(
                key: ValueKey('rp-cat-${c.name}'),
                label: problemCategoryLabel(t, c.name),
                selected: _category == c,
                onTap: () => setState(() => _category = c),
              ),
          ],
        ),
        const SizedBox(height: 16),
        JcfTextField(
          key: const ValueKey('rp-details'),
          label: t.rpTellUsMore,
          controller: _details,
          maxLines: 5,
          errorText: length > problemDetailsMax ? t.rpErrTooLong : null,
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Text(
            t.rpCount(length, problemDetailsMax),
            style: JcfText.meta,
          ),
        ),
        const SizedBox(height: 10),
        if (_screenshot == null)
          JcfButton(
            key: const ValueKey('rp-attach'),
            label: t.rpAttach,
            icon: Icons.add_photo_alternate_outlined,
            variant: JcfButtonVariant.outline,
            onPressed: _attach,
          )
        else
          JcfCard(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.memory(
                    _screenshot!,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox(
                      width: 56,
                      height: 56,
                      child: Icon(Icons.image_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(t.rpAttached, style: JcfText.small)),
                IconButton(
                  key: const ValueKey('rp-remove-shot'),
                  tooltip: t.rpRemoveScreenshot,
                  onPressed: () => setState(() => _screenshot = null),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        JcfSettingsGroup(
          children: [
            JcfSettingsSwitchRow(
              key: const ValueKey('rp-context'),
              title: t.rpIncludeContext,
              subtitle: t.rpIncludeContextSub,
              value: _includeContext,
              onChanged: (v) => setState(() => _includeContext = v),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(t.rpPrivacyNote, style: JcfText.meta),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Your reports (problem_report_reply lands here)
// ---------------------------------------------------------------------------

class MyReportsScreen extends ConsumerWidget {
  const MyReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(myReportsProvider);
    final locale = Localizations.localeOf(context).toLanguageTag();
    String status(String s) => switch (s) {
      'in_progress' => t.rpStatusInProgress,
      'resolved' => t.rpStatusResolved,
      'closed' => t.rpStatusClosed,
      _ => t.rpStatusOpen,
    };
    return SettingsScaffold(
      title: t.helpMyReports,
      children: [
        const SizedBox(height: 8),
        ...async.when(
          loading: () => [const AppLoadingState(rows: 3)],
          error: (_, _) => [
            AppErrorState(
              screen: 'settings/help/reports',
              showReport: false,
              onRetry: () => ref.invalidate(myReportsProvider),
            ),
          ],
          data: (reports) => [
            if (reports.isEmpty)
              AppEmptyState(
                icon: Icons.inbox_outlined,
                title: t.rpNoReportsTitle,
                body: t.rpNoReportsBody,
              ),
            for (final r in reports)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: JcfCard(
                  key: ValueKey('report-${r.id}'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              problemCategoryLabel(t, r.category),
                              style: JcfText.title,
                            ),
                          ),
                          JcfBadge(
                            label: status(r.status),
                            tone: r.status == 'resolved'
                                ? JcfTone.green
                                : JcfTone.blue,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        [
                          r.reference,
                          if (r.createdAt != null)
                            DateFormat.yMMMd(locale).format(r.createdAt!),
                        ].join(' · '),
                        style: JcfText.meta,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        r.details,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: JcfText.small,
                      ),
                      if (r.reply.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        JcfNote(
                          icon: Icons.reply_rounded,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.rpReplyFromOffice,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(r.reply),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
