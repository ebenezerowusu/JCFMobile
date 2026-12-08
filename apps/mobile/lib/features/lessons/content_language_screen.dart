import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/locale_prefs.dart';
import '../../l10n/app_localizations.dart';
import '../home/home_widgets.dart' show homeGutter;
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import 'content_language.dart';
import 'learn_widgets.dart';
import 'teaching_models.dart';

/// Teaching languages (design 5.27): which languages to hear and read
/// teachings in, separate from the app's own language. Only languages
/// that have teachings are offered, each with its count.
class ContentLanguageScreen extends ConsumerStatefulWidget {
  const ContentLanguageScreen({super.key});

  @override
  ConsumerState<ContentLanguageScreen> createState() =>
      _ContentLanguageScreenState();
}

class _ContentLanguageScreenState extends ConsumerState<ContentLanguageScreen> {
  Set<String>? _chosen;
  bool? _fallback;
  bool _saving = false;

  void _back() => context.canPop() ? context.pop() : context.go('/lessons');

  Future<void> _save(ContentLanguagePrefs current, Set<String> chosen) async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final available = [for (final l in current.available) l.value];
    // Choosing every language is the same as no restriction, and stays
    // right when a new language gains teachings later.
    final everything = available.isNotEmpty && available.every(chosen.contains);
    setState(() => _saving = true);
    try {
      await ref
          .read(contentLanguageProvider.notifier)
          .save(
            current.copyWith(
              languages: everything
                  ? const []
                  : [
                      for (final code in available)
                        if (chosen.contains(code)) code,
                    ],
              fallbackEnglish: _fallback ?? current.fallbackEnglish,
            ),
          );
      messenger.showSnackBar(
        SnackBar(content: Text(t.learnContentLanguageSaved)),
      );
      if (mounted) _back();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(t.genericError)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final gutter = homeGutter(context);
    final state = ref.watch(contentLanguageProvider);
    final appLanguage = languageFor(Localizations.localeOf(context)).nativeName;

    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LearnAppBar(title: t.learnContentLanguageTitle, onBack: _back),
            Expanded(
              child: state.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => ListView(
                  children: [
                    LearningPlaceholder(
                      icon: Icons.wifi_off_rounded,
                      title: t.genericError,
                      body: t.learnErrorBody,
                      actionLabel: t.learnRetryLoad,
                      onAction: () => ref.invalidate(contentLanguageProvider),
                    ),
                  ],
                ),
                data: (prefs) => _body(t, gutter, prefs, appLanguage),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(
    AppLocalizations t,
    double gutter,
    ContentLanguagePrefs prefs,
    String appLanguage,
  ) {
    final available = prefs.available;
    final chosen =
        _chosen ??
        (prefs.languages.isEmpty
            ? {for (final l in available) l.value}
            : prefs.languages.toSet());
    final fallback = _fallback ?? prefs.fallbackEnglish;
    final hasEnglish = available.any((l) => l.value == 'english');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 16),
            children: [
              Text.rich(
                TextSpan(
                  children: boldPlaceholders(
                    (m) => t.learnContentLanguageIntro(m[0]),
                    [appLanguage],
                  ),
                ),
                style: JcfText.body,
              ),
              const SizedBox(height: 14),
              if (available.isNotEmpty)
                JcfCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (var i = 0; i < available.length; i++) ...[
                        if (i > 0)
                          const Divider(height: 1, color: JcfColors.line),
                        _LanguageRow(
                          language: available[i],
                          selected: chosen.contains(available[i].value),
                          onChanged: (on) => setState(() {
                            // From the latest state, not this build's copy,
                            // so two quick taps both count.
                            final next = {...(_chosen ?? chosen)};
                            on
                                ? next.add(available[i].value)
                                : next.remove(available[i].value);
                            _chosen = next;
                          }),
                        ),
                      ],
                    ],
                  ),
                ),
              if (hasEnglish) ...[
                const SizedBox(height: 14),
                Semantics(
                  container: true,
                  child: InkWell(
                    onTap: () => setState(() => _fallback = !fallback),
                    borderRadius: BorderRadius.circular(JcfRadii.md),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.learnFallbackEnglish,
                                  style: JcfText.body.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: JcfColors.ink900,
                                  ),
                                ),
                                Text(
                                  t.learnFallbackEnglishSub,
                                  style: JcfText.meta,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          JcfSwitch(
                            value: fallback,
                            semanticsLabel: t.learnFallbackEnglish,
                            onChanged: (value) =>
                                setState(() => _fallback = value),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              if (chosen.isEmpty) ...[
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: JcfNote(
                    icon: Icons.info_outline_rounded,
                    child: Text(t.learnContentLanguageNone),
                  ),
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 16),
          child: JcfButton(
            label: t.saveAction,
            loading: _saving,
            onPressed: chosen.isEmpty || available.isEmpty
                ? null
                : () => _save(prefs, chosen),
          ),
        ),
      ],
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({
    required this.language,
    required this.selected,
    required this.onChanged,
  });

  final FacetValue language;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final name = contentLanguageName(t, language.value, language.label);
    final count = t.learnTeachingCount(language.count);
    return Semantics(
      checked: selected,
      label: '$name, $count',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => onChanged(!selected),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 58),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: JcfText.body.copyWith(
                          fontWeight: FontWeight.w700,
                          color: JcfColors.ink900,
                        ),
                      ),
                      Text(count, style: JcfText.meta),
                    ],
                  ),
                ),
                Checkbox(
                  value: selected,
                  activeColor: JcfColors.blue600,
                  onChanged: (value) => onChanged(value ?? false),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
