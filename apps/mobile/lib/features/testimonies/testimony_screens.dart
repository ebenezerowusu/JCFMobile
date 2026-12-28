import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../consultations/consultation_widgets.dart';
import '../events/event_reminders.dart' show eventClockProvider;
import '../groups/group_models.dart' show communityMemberProvider;
import '../profile/profile_models.dart' show myProfileProvider;
import 'testimony_models.dart';
import 'testimony_widgets.dart';

void _snack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

String _refusal(AppLocalizations t, Object e) => switch (e) {
  TestimonyRejected(code: 'bad_body') => t.tmErrorBody,
  TestimonyRejected(code: 'bad_title') => t.tmErrorTitle,
  TestimonyRejected(code: 'closed') => t.tmErrorClosed,
  TestimonyNotFound() => t.tmNotFound,
  _ => t.tmErrorGeneric,
};

Widget _loadingOrError(
  AppLocalizations t,
  AsyncValue<Object?> async,
  VoidCallback retry,
) {
  if (!async.hasError) {
    return const Padding(
      padding: EdgeInsets.all(32),
      child: Center(child: CircularProgressIndicator()),
    );
  }
  final missing = async.error is TestimonyNotFound;
  return SessionMessage(
    icon: missing ? Icons.search_off_rounded : Icons.wifi_off_rounded,
    title: missing ? t.tmNotFound : t.tmLoadError,
    actionLabel: missing ? null : t.learnRetryLoad,
    onAction: missing ? null : retry,
  );
}

// ---------------------------------------------------------------------------
// 17.1 Testimonies feed — guests may read
// ---------------------------------------------------------------------------

class TestimoniesScreen extends ConsumerStatefulWidget {
  const TestimoniesScreen({super.key});

  @override
  ConsumerState<TestimoniesScreen> createState() => _TestimoniesScreenState();
}

class _TestimoniesScreenState extends ConsumerState<TestimoniesScreen> {
  TestimonyTheme? _theme;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(testimonyFeedProvider(_theme));
    final rows = async.asData?.value;
    final loggedIn = ref.watch(isLoggedInProvider);
    return SessionScaffold(
      title: t.tmTitle,
      bottom: BottomAction(
        child: JcfButton(
          key: const ValueKey('tm-share'),
          label: t.tmShareYours,
          icon: Icons.add_rounded,
          onPressed: () => context.push('/testimonies/new'),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(testimonyFeedProvider(_theme)),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                JcfChip(
                  key: const ValueKey('theme-all'),
                  label: t.tmAll,
                  selected: _theme == null,
                  onTap: () => setState(() => _theme = null),
                ),
                for (final theme in const [
                  TestimonyTheme.peace,
                  TestimonyTheme.practice,
                  TestimonyTheme.family,
                  TestimonyTheme.gratitude,
                ])
                  JcfChip(
                    key: ValueKey('theme-${theme.name}'),
                    label: themeLabel(t, theme),
                    selected: _theme == theme,
                    onTap: () => setState(() => _theme = theme),
                  ),
              ],
            ),
            if (loggedIn) ...[
              const SizedBox(height: 4),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  key: const ValueKey('tm-mine-link'),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: () => context.push('/testimonies/mine'),
                  child: Text('${t.tmMineTitle} ›'),
                ),
              ),
            ],
            const SizedBox(height: 8),
            if (rows == null)
              _loadingOrError(
                t,
                async,
                () => ref.invalidate(testimonyFeedProvider(_theme)),
              )
            else if (rows.isEmpty)
              SessionMessage(icon: Icons.format_quote_rounded, title: t.tmEmpty)
            else
              for (final x in rows) ...[
                TestimonyCard(testimony: x),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 17.2 Testimony detail — guests may read
// ---------------------------------------------------------------------------

class TestimonyDetailScreen extends ConsumerWidget {
  const TestimonyDetailScreen({super.key, required this.testimonyId});

  final String testimonyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final async = ref.watch(testimonyProvider(testimonyId));
    final x = async.asData?.value;
    return SessionScaffold(
      title: x == null ? t.tmTitle : themeLabel(t, x.theme),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          if (x == null)
            _loadingOrError(
              t,
              async,
              () => ref.invalidate(testimonyProvider(testimonyId)),
            )
          else ...[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: JcfBadge(
                label: themeLabel(t, x.theme),
                tone: JcfTone.purple,
              ),
            ),
            const SizedBox(height: 10),
            Semantics(header: true, child: Text(x.title, style: JcfText.h2)),
            const SizedBox(height: 14),
            for (final para in x.body.split(RegExp(r'\n\s*\n|\n')))
              if (para.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    para.trim(),
                    style: JcfText.body.copyWith(
                      color: JcfColors.ink700,
                      height: 1.6,
                    ),
                  ),
                ),
            if (x.healthNote) ...[
              JcfNote(
                icon: Icons.health_and_safety_outlined,
                child: Text(t.tmHealthNote, style: JcfText.small),
              ),
              const SizedBox(height: 12),
            ],
            const Divider(color: JcfColors.line),
            const SizedBox(height: 10),
            Row(
              children: [
                TestimonyAvatar(testimony: x, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        authorLabel(t, x),
                        style: JcfText.title.copyWith(fontSize: 15),
                      ),
                      Text(
                        [
                          x.centre,
                          if (x.publishedAt != null)
                            t.tmSharedOn(
                              DateFormat.yMMMd(locale).format(x.publishedAt!),
                            ),
                        ].where((s) => s.isNotEmpty).join(' · '),
                        style: JcfText.meta,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 17.3 Submit testimony · 17.4 Submission review (name and permission)
// ---------------------------------------------------------------------------

class TestimonyNewScreen extends ConsumerStatefulWidget {
  const TestimonyNewScreen({super.key});

  @override
  ConsumerState<TestimonyNewScreen> createState() => _TestimonyNewScreenState();
}

class _TestimonyNewScreenState extends ConsumerState<TestimonyNewScreen> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  TestimonyDraft _draft = const TestimonyDraft();
  int _step = 0;
  bool _sending = false;
  bool _saved = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    unawaited(_applyNameDefault());
    final draft = await ref.read(testimonyDraftStoreProvider).read();
    if (draft == null || draft.isEmpty || !mounted) return;
    setState(() {
      _draft = _draft.copyWith(
        title: draft.title,
        body: draft.body,
        theme: draft.theme,
      );
      _title.text = draft.title;
      _body.text = draft.body;
      _saved = true;
    });
  }

  /// "Show my name on testimonies" (21.9, D-329) picks the starting
  /// choice; the writer can still change it for this testimony. Only a
  /// profile already loaded is used, so opening the composer never waits.
  Future<void> _applyNameDefault() async {
    if (!ref.read(isLoggedInProvider)) return;
    final profile = ref.read(myProfileProvider).asData?.value;
    if (profile == null || profile.showNameOnTestimonies || !mounted) return;
    if (_draft.nameDisplay != NameDisplay.short) return;
    setState(
      () => _draft = _draft.copyWith(nameDisplay: NameDisplay.anonymous),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _changed(TestimonyDraft next) {
    setState(() {
      _draft = next;
      _saved = false;
    });
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () async {
      await ref.read(testimonyDraftStoreProvider).write(_draft);
      if (mounted) setState(() => _saved = true);
    });
  }

  Future<void> _send() async {
    final t = AppLocalizations.of(context)!;
    setState(() => _sending = true);
    try {
      await ref.read(testimoniesRepositoryProvider).submit(_draft);
      _debounce?.cancel();
      await ref.read(testimonyDraftStoreProvider).clear();
      ref.invalidate(myTestimoniesProvider);
      if (mounted) context.pushReplacement('/testimonies/sent');
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      _snack(context, _refusal(t, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) {
      return ConsultSignInFirst(
        title: t.tmShareTitle,
        message: t.tmSignInTitle,
        body: t.tmSignInBody,
      );
    }
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step = 0);
      },
      child: _step == 0 ? _write(t) : _review(t),
    );
  }

  Widget _write(AppLocalizations t) {
    final bodyLength = _body.text.trim().length;
    final number = NumberFormat.decimalPattern(localeOf(context));
    return SessionScaffold(
      title: t.tmShareTitle,
      background: JcfColors.white,
      bottom: BottomAction(
        child: JcfButton(
          key: const ValueKey('tm-continue'),
          label: t.tmContinue,
          onPressed: _draft.ready ? () => setState(() => _step = 1) : null,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          JcfTextField(
            key: const ValueKey('tm-title'),
            label: t.tmTitleLabel,
            hint: t.tmTitleHint,
            controller: _title,
            textInputAction: TextInputAction.next,
            errorText: _title.text.trim().length > testimonyTitleMaxLength
                ? t.tmTitleTooLong(testimonyTitleMaxLength)
                : null,
            onChanged: (v) => _changed(_draft.copyWith(title: v)),
          ),
          const SizedBox(height: 14),
          JcfTextField(
            key: const ValueKey('tm-body'),
            label: t.tmBodyLabel,
            hint: t.tmBodyHint,
            controller: _body,
            maxLines: 8,
            onChanged: (v) => _changed(_draft.copyWith(body: v)),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              if (_saved && !_draft.isEmpty)
                Expanded(child: Text(t.tmDraftSaved, style: JcfText.meta))
              else
                const Spacer(),
              Text(
                t.tmCounter(
                  number.format(bodyLength),
                  number.format(testimonyBodyMaxLength),
                ),
                style: JcfText.meta.copyWith(
                  color: bodyLength > testimonyBodyMaxLength
                      ? JcfColors.rose
                      : null,
                ),
              ),
            ],
          ),
          if (bodyLength > 0 && bodyLength < testimonyBodyMinLength)
            Text(t.tmBodyTooShort, style: JcfText.meta),
          const SizedBox(height: 16),
          Text(t.tmThemeLabel, style: JcfText.eyebrow),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final theme in TestimonyTheme.values)
                JcfChip(
                  key: ValueKey('tm-theme-${theme.name}'),
                  label: themeLabel(t, theme),
                  selected: _draft.theme == theme,
                  onTap: () => _changed(_draft.copyWith(theme: theme)),
                ),
            ],
          ),
          const SizedBox(height: 16),
          JcfNote(
            icon: Icons.photo_outlined,
            child: Text(t.tmNoPhotosYet, style: JcfText.small),
          ),
        ],
      ),
    );
  }

  Widget _review(AppLocalizations t) {
    final member = ref.watch(communityMemberProvider);
    final full = (member?.fullName ?? '').trim();
    final centre = member?.centre ?? '';
    final short = shortName(full);
    final options = [
      (
        NameDisplay.short,
        [short, centre].where((s) => s.isNotEmpty).join(' · '),
        t.tmNameShortHint,
      ),
      (NameDisplay.full, full, t.tmNameFullHint),
      (NameDisplay.anonymous, t.tmAMember, t.tmNameNoneHint),
    ];
    return SessionScaffold(
      title: t.tmBeforeYouSend,
      bottom: BottomAction(
        child: JcfButton(
          key: const ValueKey('tm-send'),
          label: t.tmSendForReview,
          loading: _sending,
          onPressed: _sending ? null : _send,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          JcfCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_draft.theme != null)
                  JcfBadge(
                    label: themeLabel(t, _draft.theme!),
                    tone: JcfTone.purple,
                  ),
                const SizedBox(height: 6),
                Text(
                  _draft.title.trim(),
                  style: JcfText.title.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  _draft.body.trim(),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: JcfText.small,
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    key: const ValueKey('tm-edit'),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: () => setState(() => _step = 0),
                    child: Text(t.tmEdit),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(t.tmShowNameAs, style: JcfText.eyebrow),
          const SizedBox(height: 6),
          for (final (choice, title, hint) in options)
            if (title.isNotEmpty) ...[
              ChoiceCard(
                key: ValueKey('tm-name-${choice.name}'),
                title: title,
                body: hint,
                selected: _draft.nameDisplay == choice,
                onTap: () => setState(
                  () => _draft = _draft.copyWith(nameDisplay: choice),
                ),
              ),
              const SizedBox(height: 8),
            ],
          const SizedBox(height: 6),
          JcfCard(
            flat: true,
            padding: const EdgeInsets.all(14),
            child: MergeSemantics(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.tmAlsoWebsite,
                          style: JcfText.title.copyWith(fontSize: 15),
                        ),
                        Text(t.tmAlsoWebsiteHint, style: JcfText.meta),
                      ],
                    ),
                  ),
                  JcfSwitch(
                    key: const ValueKey('tm-website'),
                    value: _draft.websiteConsent,
                    semanticsLabel: t.tmAlsoWebsite,
                    onChanged: (v) => setState(
                      () => _draft = _draft.copyWith(websiteConsent: v),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(t.tmConsentNote, style: JcfText.meta),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 17.5 Submission confirmation
// ---------------------------------------------------------------------------

class TestimonySentScreen extends StatelessWidget {
  const TestimonySentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [JcfColors.cosmic900, JcfColors.cosmic600],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 64, 24, 24),
            children: [
              const Center(
                child: Icon(
                  Icons.favorite_rounded,
                  size: 56,
                  color: JcfColors.white,
                ),
              ),
              const SizedBox(height: 18),
              Semantics(
                header: true,
                child: Text(
                  t.tmSentTitle,
                  textAlign: TextAlign.center,
                  style: JcfText.h1.copyWith(color: JcfColors.white),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                t.tmSentBody,
                textAlign: TextAlign.center,
                style: JcfText.body.copyWith(color: JcfColors.sky200),
              ),
              const SizedBox(height: 32),
              JcfButton(
                key: const ValueKey('tm-sent-mine'),
                label: t.tmMineTitle,
                variant: JcfButtonVariant.white,
                onPressed: () => context.go('/testimonies/mine'),
              ),
              const SizedBox(height: 8),
              TextButton(
                key: const ValueKey('tm-sent-back'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  foregroundColor: JcfColors.white,
                ),
                onPressed: () => context.go('/testimonies'),
                child: Text(t.tmBackToFeed),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 17.6 My testimonies
// ---------------------------------------------------------------------------

/// The line under a testimony in my list: what is happening to it.
String testimonyStatusLine(
  AppLocalizations t,
  Testimony x, {
  required String shownAs,
}) => switch (x.status) {
  TestimonyStatus.changesSuggested => t.tmLineSuggested,
  TestimonyStatus.submitted || TestimonyStatus.inReview => t.tmLineWaiting,
  TestimonyStatus.published =>
    x.websiteConsent
        ? t.tmLinePublishedWeb(shownAs)
        : t.tmLinePublished(shownAs),
  TestimonyStatus.declined =>
    x.declineReason.isEmpty ? t.tmLineDeclined : x.declineReason,
  TestimonyStatus.withdrawn => t.tmLineWithdrawn,
};

String _shownAs(AppLocalizations t, Testimony x) {
  if (x.nameDisplay == NameDisplay.anonymous || x.anonymous) return t.tmAMember;
  return [
    x.authorName!,
    if (x.nameDisplay == NameDisplay.short) x.centre,
  ].where((s) => s.isNotEmpty).join(' · ');
}

class MyTestimoniesScreen extends ConsumerWidget {
  const MyTestimoniesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) {
      return ConsultSignInFirst(
        title: t.tmMineTitle,
        message: t.tmSignInTitle,
        body: t.tmSignInBody,
      );
    }
    final locale = localeOf(context);
    final now = ref.watch(eventClockProvider)();
    final async = ref.watch(myTestimoniesProvider);
    final rows = async.asData?.value;
    return SessionScaffold(
      title: t.tmMineTitle,
      bottom: BottomAction(
        child: JcfButton(
          key: const ValueKey('tm-share-another'),
          label: t.tmShareAnother,
          variant: JcfButtonVariant.outline,
          onPressed: () => context.push('/testimonies/new'),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(myTestimoniesProvider),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            if (rows == null)
              _loadingOrError(
                t,
                async,
                () => ref.invalidate(myTestimoniesProvider),
              )
            else if (rows.isEmpty)
              SessionMessage(
                icon: Icons.format_quote_rounded,
                title: t.tmMineEmpty,
              )
            else
              for (final x in rows) ...[
                _MyRow(testimony: x, when: _when(t, locale, x, now)),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }

  static String _when(
    AppLocalizations t,
    String locale,
    Testimony x,
    DateTime now,
  ) {
    final d = x.status == TestimonyStatus.published
        ? (x.publishedAt ?? x.submittedAt)
        : x.submittedAt;
    if (d == null) return '';
    if (DateUtils.isSameDay(d, now)) return t.tmToday;
    final day = DateFormat.MMMd(locale).format(d);
    return x.status == TestimonyStatus.published ? day : t.tmSentOn(day);
  }
}

class _MyRow extends StatelessWidget {
  const _MyRow({required this.testimony, required this.when});

  final Testimony testimony;
  final String when;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final x = testimony;
    final (status, tone) = testimonyStatusBadge(t, x.status);
    return JcfCard(
      key: ValueKey('my-testimony-${x.id}'),
      padding: const EdgeInsets.all(14),
      onTap: () => context.push('/testimonies/mine/${x.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              JcfBadge(label: status, tone: tone),
              if (when.isNotEmpty) Text(when, style: JcfText.meta),
            ],
          ),
          const SizedBox(height: 6),
          Text(x.title, style: JcfText.title.copyWith(fontSize: 16)),
          const SizedBox(height: 2),
          Text(
            testimonyStatusLine(t, x, shownAs: _shownAs(t, x)),
            style: JcfText.small,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 17.7 Testimony pending moderation · editor suggested a change
// ---------------------------------------------------------------------------

class MyTestimonyScreen extends ConsumerStatefulWidget {
  const MyTestimonyScreen({super.key, required this.testimonyId});

  final String testimonyId;

  @override
  ConsumerState<MyTestimonyScreen> createState() => _MyTestimonyScreenState();
}

class _MyTestimonyScreenState extends ConsumerState<MyTestimonyScreen> {
  bool _suggested = true;
  bool _busy = false;

  Future<void> _act(
    Future<Testimony> Function(TestimoniesRepository, String) action,
    String done,
  ) async {
    final t = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      await action(ref.read(testimoniesRepositoryProvider), widget.testimonyId);
      ref.invalidate(myTestimonyProvider(widget.testimonyId));
      ref.invalidate(myTestimoniesProvider);
      ref.invalidate(testimonyFeedProvider);
      if (mounted) _snack(context, done);
    } catch (e) {
      if (mounted) _snack(context, _refusal(t, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _withdraw() async {
    final t = AppLocalizations.of(context)!;
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t.tmWithdrawTitle),
        content: Text(t.tmWithdrawBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(t.tmKeepIt),
          ),
          TextButton(
            key: const ValueKey('tm-withdraw-confirm'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(t.tmWithdraw),
          ),
        ],
      ),
    );
    if (sure == true && mounted) {
      await _act((r, id) => r.withdraw(id), t.tmWithdrawn);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) {
      return ConsultSignInFirst(
        title: t.tmYourTestimony,
        message: t.tmSignInTitle,
        body: t.tmSignInBody,
      );
    }
    final async = ref.watch(myTestimonyProvider(widget.testimonyId));
    final x = async.asData?.value;
    if (x == null) {
      return SessionScaffold(
        title: t.tmYourTestimony,
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _loadingOrError(
              t,
              async,
              () => ref.invalidate(myTestimonyProvider(widget.testimonyId)),
            ),
          ],
        ),
      );
    }
    final (status, tone) = testimonyStatusBadge(t, x.status);
    final suggesting =
        x.status == TestimonyStatus.changesSuggested &&
        x.suggestedBody.isNotEmpty;
    final Widget? bottom = suggesting
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              JcfButton(
                key: const ValueKey('tm-approve'),
                label: t.tmApprovePublish,
                loading: _busy,
                onPressed: _busy
                    ? null
                    : () =>
                          _act((r, id) => r.approveEdit(id), t.tmPublishedNow),
              ),
              const SizedBox(height: 6),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  JcfButton(
                    key: const ValueKey('tm-keep'),
                    label: t.tmKeepMine,
                    variant: JcfButtonVariant.outline,
                    expand: false,
                    onPressed: _busy
                        ? null
                        : () =>
                              _act((r, id) => r.keepOriginal(id), t.tmKeptMine),
                  ),
                  JcfButton(
                    key: const ValueKey('tm-withdraw'),
                    label: t.tmWithdraw,
                    variant: JcfButtonVariant.ghost,
                    expand: false,
                    onPressed: _busy ? null : _withdraw,
                  ),
                ],
              ),
            ],
          )
        : x.canWithdraw
        ? JcfButton(
            key: const ValueKey('tm-withdraw'),
            label: t.tmWithdraw,
            variant: JcfButtonVariant.ghost,
            loading: _busy,
            onPressed: _busy ? null : _withdraw,
          )
        : null;
    return SessionScaffold(
      title: t.tmYourTestimony,
      background: JcfColors.white,
      bottom: bottom == null ? null : BottomAction(child: bottom),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: JcfBadge(label: status, tone: tone),
          ),
          const SizedBox(height: 10),
          Semantics(header: true, child: Text(x.title, style: JcfText.h2)),
          const SizedBox(height: 8),
          Text(
            testimonyStatusLine(t, x, shownAs: _shownAs(t, x)),
            style: JcfText.small,
          ),
          if (suggesting) ...[
            if (x.editorNote.isNotEmpty) ...[
              const SizedBox(height: 12),
              JcfNote(
                icon: Icons.edit_note_rounded,
                child: Text(t.tmFromEditor(x.editorNote), style: JcfText.small),
              ),
            ],
            const SizedBox(height: 14),
            JcfSegmented<bool>(
              segments: [(true, t.tmSuggested), (false, t.tmWhatYouWrote)],
              selected: _suggested,
              onChanged: (v) => setState(() => _suggested = v),
            ),
          ],
          const SizedBox(height: 14),
          Text(
            suggesting && _suggested ? x.suggestedBody : x.body,
            key: const ValueKey('tm-shown-body'),
            style: JcfText.body.copyWith(color: JcfColors.ink700, height: 1.6),
          ),
          if (x.status == TestimonyStatus.declined &&
              x.declineReason.isNotEmpty) ...[
            const SizedBox(height: 14),
            JcfCard(
              flat: true,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.tmEditorSaid, style: JcfText.meta),
                  const SizedBox(height: 4),
                  Text(x.declineReason, style: JcfText.small),
                ],
              ),
            ),
          ],
          if (x.status == TestimonyStatus.published) ...[
            const SizedBox(height: 14),
            TextButton(
              key: const ValueKey('tm-see-public'),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () => context.push('/testimonies/${x.id}'),
              child: Text('${t.tmSeeInApp} ›'),
            ),
          ],
        ],
      ),
    );
  }
}
