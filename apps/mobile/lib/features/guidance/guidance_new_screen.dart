import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../consultations/consultation_widgets.dart';
import 'guidance_models.dart';
import 'guidance_screens.dart';

/// A new request (design 12.2–12.6): what kind, what about, the letter,
/// then reading it once more. One question per screen; the draft is saved
/// on the device as the member types (D-268). Attachments (12.5) are not
/// taken yet (D-267), so there are three steps. [followUp] links the new
/// request back to an answered one and starts at the letter.
class GuidanceNewScreen extends ConsumerStatefulWidget {
  const GuidanceNewScreen({super.key, this.followUp});

  final GuidanceRequest? followUp;

  @override
  ConsumerState<GuidanceNewScreen> createState() => _GuidanceNewScreenState();
}

const _kindStep = 0, _categoryStep = 1, _writeStep = 2, _reviewStep = 3;
const _steps = 3;

class _GuidanceNewScreenState extends ConsumerState<GuidanceNewScreen> {
  int _step = _kindStep;
  GuidanceDraft _draft = const GuidanceDraft();
  final _title = TextEditingController();
  final _body = TextEditingController();
  Timer? _save;
  bool _saved = false;
  bool _sending = false;
  late final GuidanceDraftStore _store;

  @override
  void initState() {
    super.initState();
    // Kept so dispose can flush the draft without reading ref.
    _store = ref.read(guidanceDraftStoreProvider);
    final f = widget.followUp;
    if (f != null) {
      _draft = GuidanceDraft(
        kind: f.kind,
        categoryId: f.categoryId,
        followUpOf: f.id,
      );
      _step = _writeStep;
    } else {
      _restore();
    }
  }

  Future<void> _restore() async {
    final saved = await _store.read();
    if (!mounted || saved == null || saved.followUpOf != null) return;
    setState(() {
      _draft = saved;
      _title.text = saved.title;
      _body.text = saved.body;
    });
  }

  @override
  void dispose() {
    if (_save?.isActive ?? false) {
      _save!.cancel();
      _persist();
    }
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _persist() {
    if (_draft.isEmpty && _draft.kind == null) {
      _store.clear();
    } else {
      _store.write(_draft);
    }
  }

  void _changed() {
    _draft = _draft.copyWith(title: _title.text, body: _body.text);
    _save?.cancel();
    _save = Timer(const Duration(milliseconds: 600), () {
      _persist();
      if (mounted) setState(() => _saved = true);
    });
    setState(() => _saved = false);
  }

  void _go(int step) => setState(() => _step = step);

  bool get _atStart =>
      _step == _kindStep || (widget.followUp != null && _step == _writeStep);

  void _back() {
    if (_atStart) {
      context.canPop() ? context.pop() : context.go('/guidance');
    } else {
      _go(_step - 1);
    }
  }

  Future<void> _send() async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = true);
    try {
      final sent = await ref.read(guidanceRepositoryProvider).send(_draft);
      _save?.cancel();
      await _store.clear();
      ref.invalidate(guidanceListProvider);
      if (widget.followUp != null) {
        ref.invalidate(guidanceDetailProvider(widget.followUp!.id));
      }
      if (!mounted) return;
      context.pushReplacement('/guidance/${sent.id}/sent', extra: sent);
    } on GuidanceRejected catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            e.code == 'too_many' ? t.guideTooMany : t.guideSendError,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _sending = false);
      messenger.showSnackBar(SnackBar(content: Text(t.guideSendError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) {
      return ConsultSignInFirst(
        title: t.guideNewTitle,
        message: t.guideSignInTitle,
        body: t.guideSignInBody,
      );
    }
    final options =
        ref.watch(guidanceOptionsProvider).asData?.value ??
        const GuidanceOptions();
    final (body, action) = switch (_step) {
      _kindStep => _kind(t),
      _categoryStep => _category(t, options),
      _writeStep => _write(t, options),
      _ => _review(t, options),
    };
    return PopScope(
      canPop: _atStart,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: JcfColors.sky25,
        bottomNavigationBar: BottomAction(child: action),
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 16, 6),
                child: Row(
                  children: [
                    JcfIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: t.back,
                      onPressed: _back,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          _step == _reviewStep
                              ? t.guideReviewTitle
                              : t.guideNewTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: JcfText.appBar,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  // A new step starts at its top.
                  key: ValueKey('step-$_step'),
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    if (_step < _reviewStep) ...[
                      WizardProgress(
                        label: t.guideStepOf(_step + 1, _steps),
                        value: (_step + 1) / _steps,
                      ),
                      const SizedBox(height: 16),
                    ],
                    ...body,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- 12.2 kind --------------------------------------------------------

  (List<Widget>, Widget) _kind(AppLocalizations t) => (
    [
      Text(t.guideKindQuestion, style: JcfText.h2),
      const SizedBox(height: 14),
      ChoiceCard(
        key: const ValueKey('kind-guidance'),
        icon: Icons.explore_rounded,
        title: t.guideKindGuidance,
        body: t.guideKindGuidanceBody,
        selected: _draft.kind == GuidanceKind.guidance,
        onTap: () => setState(() {
          _draft = _draft.copyWith(kind: GuidanceKind.guidance);
          _persist();
        }),
      ),
      const SizedBox(height: 10),
      ChoiceCard(
        key: const ValueKey('kind-prayer'),
        icon: Icons.volunteer_activism_rounded,
        title: t.guideKindPrayer,
        body: t.guideKindPrayerBody,
        selected: _draft.kind == GuidanceKind.prayer,
        onTap: () => setState(() {
          _draft = _draft.copyWith(kind: GuidanceKind.prayer);
          _persist();
        }),
      ),
      const SizedBox(height: 16),
      Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(t.guideTalkInPerson, style: JcfText.small),
          TextButton(
            key: const ValueKey('guide-book-instead'),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => context.push('/consultations/book'),
            child: Text(t.guideBookInstead),
          ),
        ],
      ),
    ],
    JcfButton(
      key: const ValueKey('guide-continue'),
      label: t.continueLabel,
      onPressed: _draft.kind == null ? null : () => _go(_categoryStep),
    ),
  );

  // --- 12.3 category ----------------------------------------------------

  (List<Widget>, Widget) _category(AppLocalizations t, GuidanceOptions o) => (
    [
      Text(t.guideCategoryQuestion, style: JcfText.h2),
      const SizedBox(height: 4),
      Text(t.guideCategoryHint, style: JcfText.small),
      const SizedBox(height: 14),
      for (final c in o.categories) ...[
        ChoiceCard(
          key: ValueKey('category-${c.id}'),
          title: c.name,
          body: c.description,
          selected: _draft.categoryId == c.id,
          onTap: () => setState(() {
            _draft = _draft.copyWith(categoryId: c.id);
            _persist();
          }),
        ),
        const SizedBox(height: 8),
      ],
    ],
    JcfButton(
      key: const ValueKey('guide-continue'),
      label: t.continueLabel,
      onPressed: _draft.categoryId == null && o.categories.isNotEmpty
          ? null
          : () => _go(_writeStep),
    ),
  );

  // --- 12.4 write -------------------------------------------------------

  (List<Widget>, Widget) _write(AppLocalizations t, GuidanceOptions o) {
    final locale = localeOf(context);
    final count = NumberFormat.decimalPattern(locale);
    final length = _body.text.length;
    final tooLong =
        length > o.bodyMaxLength || _title.text.length > o.titleMaxLength;
    final ready =
        _title.text.trim().isNotEmpty &&
        _body.text.trim().isNotEmpty &&
        !tooLong;
    return (
      [
        if (widget.followUp != null) ...[
          JcfNote(
            icon: Icons.link_rounded,
            child: Text(
              t.guideFollowUpOf(widget.followUp!.reference),
              style: JcfText.small,
            ),
          ),
          const SizedBox(height: 12),
        ],
        JcfTextField(
          key: const ValueKey('guide-title'),
          label: t.guideTitleLabel,
          hint: t.guideTitleHint,
          controller: _title,
          textInputAction: TextInputAction.next,
          onChanged: (_) => _changed(),
          errorText: _title.text.length > o.titleMaxLength
              ? t.guideTooLong
              : null,
        ),
        const SizedBox(height: 14),
        JcfTextField(
          key: const ValueKey('guide-body'),
          label: t.guideBodyLabel,
          hint: t.guideBodyHint,
          controller: _body,
          maxLines: 10,
          keyboardType: TextInputType.multiline,
          onChanged: (_) => _changed(),
          errorText: length > o.bodyMaxLength ? t.guideTooLong : null,
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            if (_saved)
              Expanded(
                child: Text(
                  t.guideDraftSaved,
                  key: const ValueKey('guide-draft-saved'),
                  style: JcfText.meta.copyWith(color: JcfColors.green),
                ),
              )
            else
              const Spacer(),
            Text(
              t.guideCount(count.format(length), count.format(o.bodyMaxLength)),
              style: JcfText.meta,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(t.guideWriteTip, style: JcfText.meta),
      ],
      JcfButton(
        key: const ValueKey('guide-continue'),
        label: t.continueLabel,
        onPressed: ready ? () => _go(_reviewStep) : null,
      ),
    );
  }

  // --- 12.6 review ------------------------------------------------------

  (List<Widget>, Widget) _review(AppLocalizations t, GuidanceOptions o) {
    final category = o.categories
        .where((c) => c.id == _draft.categoryId)
        .firstOrNull;
    return (
      [
        JcfCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  JcfBadge(
                    label: guidanceKindLabel(
                      t,
                      _draft.kind ?? GuidanceKind.guidance,
                    ),
                  ),
                  if (category != null)
                    JcfBadge(label: category.name, tone: JcfTone.purple),
                ],
              ),
              const SizedBox(height: 10),
              Text(_draft.title.trim(), style: JcfText.h3),
              const SizedBox(height: 8),
              Text(
                _draft.body.trim(),
                style: JcfText.body.copyWith(height: 1.6),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  key: const ValueKey('guide-edit'),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: () => _go(_writeStep),
                  child: Text(t.consultEdit),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        JcfNote(
          icon: Icons.lock_outline_rounded,
          child: Text(t.guideReviewPrivacy, style: JcfText.small),
        ),
      ],
      JcfButton(
        key: const ValueKey('guide-send'),
        label: t.guideSend,
        loading: _sending,
        onPressed: _sending ? null : _send,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 12.7 Submission confirmation
// ---------------------------------------------------------------------------

class GuidanceSentScreen extends ConsumerWidget {
  const GuidanceSentScreen({super.key, required this.requestId, this.initial});

  final String requestId;
  final GuidanceRequest? initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final r =
        initial ?? ref.watch(guidanceDetailProvider(requestId)).asData?.value;
    final days = r?.replyDays ?? 14;
    return SessionScaffold(
      title: t.guideSentTitle,
      close: true,
      bottom: BottomAction(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            JcfButton(
              key: const ValueKey('guide-view-mine'),
              label: t.guideViewMine,
              onPressed: () => context.go('/guidance/mine'),
            ),
            const SizedBox(height: 4),
            JcfButton(
              label: t.consultBackHome,
              variant: JcfButtonVariant.ghost,
              onPressed: () => context.go('/home'),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const Center(
            child: JcfIconTile(
              icon: Icons.send_rounded,
              size: 64,
              tone: JcfTone.green,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            t.guideSentTitle,
            style: JcfText.h2,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            t.guideSentBody(guidanceReplyTime(t, days)),
            style: JcfText.body,
            textAlign: TextAlign.center,
          ),
          if (r != null && r.reference.isNotEmpty) ...[
            const SizedBox(height: 18),
            JcfCard(
              flat: true,
              child: Column(
                children: [
                  Text(t.guideReference.toUpperCase(), style: JcfText.eyebrow),
                  const SizedBox(height: 4),
                  SelectableText(r.reference, style: JcfText.h3),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
