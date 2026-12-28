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

/// One request (design 12.9 waiting, 12.10 the reply, 12.11 closed). The
/// reply is shown like a letter with nothing competing for attention.
/// Opening the thread marks the replies read. A closed request can be read
/// forever, and a follow-up links back to it.
class GuidanceDetailScreen extends ConsumerStatefulWidget {
  const GuidanceDetailScreen({super.key, required this.requestId});

  final String requestId;

  @override
  ConsumerState<GuidanceDetailScreen> createState() =>
      _GuidanceDetailScreenState();
}

class _GuidanceDetailScreenState extends ConsumerState<GuidanceDetailScreen> {
  final _addition = TextEditingController();
  bool _adding = false;
  bool _busy = false;
  bool _readAll = false;
  bool _markedRead = false;
  GuidanceRequest? _override;

  String get _id => widget.requestId;

  @override
  void dispose() {
    _addition.dispose();
    super.dispose();
  }

  Future<void> _markRead(GuidanceRequest r) async {
    if (_markedRead || r.unreadReplies == 0) return;
    _markedRead = true;
    try {
      await ref.read(guidanceRepositoryProvider).markRead(_id);
      if (!mounted) return;
      setState(() => _override = r.asRead());
      ref.invalidate(guidanceListProvider);
    } catch (_) {
      // Stays unread; the next visit tries again.
      _markedRead = false;
    }
  }

  Future<void> _run(
    Future<GuidanceRequest> Function(GuidanceRepository repo) action, {
    String? done,
  }) async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final updated = await action(ref.read(guidanceRepositoryProvider));
      if (!mounted) return;
      setState(() => _override = updated);
      ref.invalidate(guidanceListProvider);
      if (done != null) messenger.showSnackBar(SnackBar(content: Text(done)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(t.guideSendError)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _withdraw() async {
    final t = AppLocalizations.of(context)!;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.guideWithdrawTitle),
        content: Text(t.guideWithdrawBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.guideKeep),
          ),
          TextButton(
            key: const ValueKey('withdraw-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.guideWithdrawConfirm),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    await _run((repo) => repo.withdraw(_id), done: t.guideWithdrawn);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) {
      return ConsultSignInFirst(
        title: t.guideRequestTitle,
        message: t.guideSignInTitle,
        body: t.guideSignInBody,
      );
    }
    final async = ref.watch(guidanceDetailProvider(_id));
    ref.listen(guidanceDetailProvider(_id), (_, next) {
      if (next.isLoading) return;
      final r = next.asData?.value;
      if (r != null) {
        _override = null;
        _markRead(r);
      }
    });
    final r = _override ?? async.asData?.value;
    if (r == null) {
      final missing = async.error is GuidanceNotFound;
      return SessionScaffold(
        title: t.guideRequestTitle,
        body: async.hasError
            ? SessionMessage(
                icon: missing
                    ? Icons.search_off_rounded
                    : Icons.wifi_off_rounded,
                title: missing ? t.guideNotFound : t.guideLoadError,
                actionLabel: missing ? null : t.learnRetryLoad,
                onAction: () => ref.invalidate(guidanceDetailProvider(_id)),
              )
            : const Center(child: CircularProgressIndicator()),
      );
    }
    final locale = localeOf(context);
    String day(DateTime d) => DateFormat.MMMd(locale).format(d);
    final (status, tone) = guidanceStatusBadge(t, r.status);
    final letter = r.letter;
    final closed =
        r.status == GuidanceStatus.closed ||
        r.status == GuidanceStatus.withdrawn;

    return SessionScaffold(
      title: t.guideRequestTitle,
      subtitle: r.reference,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(guidanceDetailProvider(_id)),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                JcfBadge(label: status, tone: tone),
                if (closed)
                  Text(
                    r.status == GuidanceStatus.withdrawn
                        ? t.guideWithdrawnOn(day(r.closedAt ?? r.createdAt))
                        : r.answeredAt == null
                        ? ''
                        : r.closedBy == 'member'
                        ? t.guideClosedByYou(day(r.answeredAt!))
                        : t.guideClosedByTeam(day(r.answeredAt!)),
                    style: JcfText.meta,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Semantics(header: true, child: Text(r.title, style: JcfText.h2)),
            if (r.followUpOf != null) ...[
              const SizedBox(height: 4),
              InkWell(
                onTap: () => context.push('/guidance/${r.followUpOf!.id}'),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      t.guideFollowUpOf(r.followUpOf!.reference),
                      style: JcfText.link,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            if (r.status.open) ...[
              StatusSteps(
                steps: [
                  (
                    t.guideStatusSent,
                    DateFormat.MMMEd(locale).add_jm().format(r.createdAt),
                    true,
                    false,
                  ),
                  (
                    t.guideStatusWithMaster,
                    r.withMasterAt == null
                        ? ''
                        : t.guideSince(day(r.withMasterAt!)),
                    r.status == GuidanceStatus.withMaster,
                    r.status == GuidanceStatus.sent,
                  ),
                  (
                    t.guideStatusAnswered,
                    t.guideUsuallyWithin(guidanceReplyTime(t, r.replyDays)),
                    false,
                    r.status == GuidanceStatus.withMaster,
                  ),
                ],
              ),
              const SizedBox(height: 4),
            ],
            if (letter != null)
              _Letter(
                key: const ValueKey('guide-letter'),
                heading: t.guideYouWrote(day(letter.createdAt)),
                body: letter.body,
                collapsed: !_readAll && r.replies.isNotEmpty,
                onReadAll: () => setState(() => _readAll = true),
              ),
            for (final m in r.additions) ...[
              const SizedBox(height: 10),
              _Letter(heading: t.guideYouAdded(day(m.createdAt)), body: m.body),
            ],
            for (final m in r.replies) ...[
              const SizedBox(height: 14),
              _Reply(message: m),
            ],
            const SizedBox(height: 16),
            if (r.status == GuidanceStatus.answered) ...[
              Text(
                t.guideHelpfulQuestion,
                style: JcfText.title.copyWith(fontSize: 15),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  JcfChip(
                    key: const ValueKey('helpful-yes'),
                    label: t.guideHelpfulYes,
                    selected: r.helpful == true,
                    onTap: _busy
                        ? null
                        : () => _run((repo) => repo.setHelpful(_id, true)),
                  ),
                  JcfChip(
                    key: const ValueKey('helpful-no'),
                    label: t.guideHelpfulNo,
                    selected: r.helpful == false,
                    onTap: _busy
                        ? null
                        : () => _run((repo) => repo.setHelpful(_id, false)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            if (r.canAdd) ...[
              if (_adding) ...[
                JcfTextField(
                  key: const ValueKey('guide-addition'),
                  label: t.guideAddHint,
                  controller: _addition,
                  maxLines: 5,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 8),
                JcfButton(
                  key: const ValueKey('guide-add-send'),
                  label: t.guideAddSend,
                  loading: _busy,
                  onPressed:
                      _busy ||
                          _addition.text.trim().isEmpty ||
                          _addition.text.length > guidanceBodyMaxLength
                      ? null
                      : () async {
                          await _run(
                            (repo) => repo.add(_id, _addition.text),
                            done: t.guideAdded,
                          );
                          if (mounted) {
                            setState(() {
                              _adding = false;
                              _addition.clear();
                            });
                          }
                        },
                ),
              ] else
                JcfButton(
                  key: const ValueKey('guide-add'),
                  label: t.guideAddSomething,
                  icon: Icons.add_rounded,
                  variant: JcfButtonVariant.soft,
                  onPressed: () => setState(() => _adding = true),
                ),
              const SizedBox(height: 8),
            ],
            if (r.canWithdraw)
              JcfButton(
                key: const ValueKey('guide-withdraw'),
                label: t.guideWithdraw,
                variant: JcfButtonVariant.ghost,
                onPressed: _busy ? null : _withdraw,
              ),
            if (r.followUps.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(t.guideFollowUps.toUpperCase(), style: JcfText.eyebrow),
              const SizedBox(height: 8),
              for (final f in r.followUps) ...[
                JcfCard(
                  flat: true,
                  padding: EdgeInsets.zero,
                  child: JcfListRow(
                    title: f.title,
                    subtitle:
                        '${f.reference} · ${guidanceStatusBadge(t, f.status).$1}',
                    showChevron: true,
                    onTap: () => context.push('/guidance/${f.id}'),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
            if (closed) ...[
              const SizedBox(height: 8),
              JcfNote(
                icon: Icons.lock_outline_rounded,
                child: Text(t.guideClosedNote, style: JcfText.small),
              ),
              const SizedBox(height: 12),
            ],
            if (r.canFollowUp)
              JcfButton(
                key: const ValueKey('guide-follow-up'),
                label: t.guideAskFollowUp,
                variant: JcfButtonVariant.outline,
                onPressed: () => context.push('/guidance/new', extra: r),
              ),
            if (r.canClose) ...[
              const SizedBox(height: 8),
              JcfButton(
                key: const ValueKey('guide-close'),
                label: t.guideThankClose,
                loading: _busy,
                onPressed: _busy
                    ? null
                    : () => _run(
                        (repo) => repo.close(_id, helpful: r.helpful),
                        done: t.guideClosedDone,
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Letter extends StatelessWidget {
  const _Letter({
    super.key,
    required this.heading,
    required this.body,
    this.collapsed = false,
    this.onReadAll,
  });

  final String heading;
  final String body;
  final bool collapsed;
  final VoidCallback? onReadAll;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return JcfCard(
      flat: true,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(heading.toUpperCase(), style: JcfText.eyebrow),
          const SizedBox(height: 6),
          Text(
            body,
            maxLines: collapsed ? 4 : null,
            overflow: collapsed ? TextOverflow.ellipsis : null,
            style: JcfText.body.copyWith(height: 1.55),
          ),
          if (collapsed)
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: onReadAll,
              child: Text(t.guideReadAll),
            ),
        ],
      ),
    );
  }
}

/// The reply, shown like a letter (12.10).
class _Reply extends StatelessWidget {
  const _Reply({required this.message});

  final GuidanceMessage message;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final m = message;
    final teaching = m.teaching;
    return JcfCard(
      key: ValueKey('guide-reply-${m.id}'),
      borderColor: JcfColors.sky200,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t
                .guideReplyHeading(DateFormat.MMMd(locale).format(m.createdAt))
                .toUpperCase(),
            style: JcfText.eyebrow,
          ),
          const SizedBox(height: 10),
          Text(m.body, style: JcfText.body.copyWith(height: 1.7, fontSize: 16)),
          if (teaching != null && teaching.slug.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              t.guideSuggestedTeaching.toUpperCase(),
              style: JcfText.eyebrow,
            ),
            const SizedBox(height: 6),
            JcfCard(
              flat: true,
              padding: EdgeInsets.zero,
              child: JcfListRow(
                leading: const JcfIconTile(
                  icon: Icons.play_circle_rounded,
                  size: 40,
                ),
                title: teaching.title,
                subtitle: teaching.durationMinutes == null
                    ? null
                    : t.qaMinutes(teaching.durationMinutes!),
                showChevron: true,
                onTap: () => context.push('/lessons/${teaching.slug}'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
