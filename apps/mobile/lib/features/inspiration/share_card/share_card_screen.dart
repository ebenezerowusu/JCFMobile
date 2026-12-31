import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/adaptive_button_row.dart';
import '../../../l10n/app_localizations.dart';
import '../inspiration_detail_repository.dart' show InspirationNotFound;
import 'share_card_canvas.dart';
import 'share_card_models.dart';
import 'share_card_renderer.dart';

/// The largest side of the on-screen preview (design 4.5).
const _previewSide = 300.0;

/// Composer for the Daily Inspiration share card (design 4.5). Available
/// to everyone — sharing a public inspiration needs no account.
///
/// The design shows style, format and one "logo & website" switch; the
/// composer's other settings sit under "More options" (D-101).
class ShareCardScreen extends ConsumerStatefulWidget {
  const ShareCardScreen({super.key, required this.identifier});

  final String identifier;

  @override
  ConsumerState<ShareCardScreen> createState() => _ShareCardScreenState();
}

class _ShareCardScreenState extends ConsumerState<ShareCardScreen> {
  ShareCardConfiguration? _config;
  bool _moreOpen = false;

  /// Only one render may run at a time, so a double tap cannot start two.
  bool _saving = false;
  bool _sharing = false;

  bool get _busy => _saving || _sharing;

  ShareCardConfiguration _configFor(ShareCardData data) =>
      _config ??= ShareCardConfiguration.defaults(data);

  void _update(
    ShareCardData data,
    ShareCardConfiguration Function(ShareCardConfiguration) change,
  ) {
    setState(() => _config = change(_configFor(data)));
  }

  /// Switching format keeps the settings that still apply, but moves off a
  /// template that has no artwork for the new format rather than stretching.
  void _setFormat(ShareCardData data, ShareCardFormat format) {
    final current = _configFor(data);
    var templateId = current.templateId;
    if (!data.templateById(templateId).supports(format)) {
      final fallback = data.templates.firstWhere(
        (t) => t.supports(format),
        orElse: () => data.templateById(data.defaultTemplateId),
      );
      templateId = fallback.id;
    }
    _update(data, (c) => c.copyWith(format: format, templateId: templateId));
  }

  void _setTemplate(ShareCardData data, ShareCardTemplate template) {
    // Follow the template's recommended colour unless the user already
    // chose the other one deliberately.
    final current = _configFor(data);
    final previous = data.templateById(current.templateId);
    final followed = current.textColor == previous.recommendedTextColor;
    _update(
      data,
      (c) => c.copyWith(
        templateId: template.id,
        textColor: followed ? template.recommendedTextColor : c.textColor,
      ),
    );
  }

  Future<void> _save(ShareCardData data) async {
    if (_busy) return;
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      final bytes = await renderShareCard(
        context: context,
        data: data,
        config: _configFor(data),
      );
      // Permission is requested here, when the user asks to save — never on
      // opening the composer.
      if (!await Gal.hasAccess(toAlbum: true)) {
        final granted = await Gal.requestAccess(toAlbum: true);
        if (!granted) {
          messenger.showSnackBar(SnackBar(content: Text(t.permissionDenied)));
          return;
        }
      }
      // The gallery adds ".png" to the name itself.
      await Gal.putImageBytes(
        bytes,
        name: shareCardFileName(
          data,
          _configFor(data).format,
          extension: false,
        ),
      );
      messenger.showSnackBar(SnackBar(content: Text(t.imageSaved)));
    } on GalException catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            error.type == GalExceptionType.accessDenied
                ? t.permissionDenied
                : t.unableToSave,
          ),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(t.unableToGenerate)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _share(ShareCardData data) async {
    if (_busy) return;
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sharing = true);
    try {
      final bytes = await renderShareCard(
        context: context,
        data: data,
        config: _configFor(data),
      );
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              bytes,
              name: shareCardFileName(data, _configFor(data).format),
              mimeType: 'image/png',
            ),
          ],
          text: data.canonicalUrl,
        ),
      );
    } catch (_) {
      // If the image cannot be produced, the link is still shareable.
      messenger.showSnackBar(
        SnackBar(
          content: Text(t.unableToGenerate),
          action: SnackBarAction(
            label: t.shareLink,
            onPressed: () =>
                SharePlus.instance.share(ShareParams(text: data.canonicalUrl)),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  void _close() => context.canPop() ? context.pop() : context.go('/home');

  /// The one design switch: the logo and the website line together.
  bool _brandingOn(ShareCardData data, ShareCardConfiguration config) =>
      config.showLogo && (config.showWebsite || data.websiteLabel.isEmpty);

  void _setBranding(ShareCardData data, bool on) => _update(
    data,
    (c) => c.copyWith(
      showLogo: on,
      showWebsite: on && data.websiteLabel.isNotEmpty,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(shareCardDataProvider(widget.identifier));
    final data = async.asData?.value;
    final composing = data != null && data.sharingAllowed;

    return Scaffold(
      backgroundColor: JcfColors.sky50,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
              child: Row(
                children: [
                  JcfIconButton(
                    icon: Icons.close_rounded,
                    tooltip: t.closeLabel,
                    onPressed: _close,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        t.shareCardTitle,
                        textAlign: TextAlign.center,
                        style: JcfText.h3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Keeps the title centred when Reset is absent.
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: JcfSpacing.minTap,
                    ),
                    child: composing
                        ? JcfButton(
                            key: const ValueKey('share-card-reset'),
                            label: t.resetLabel,
                            variant: JcfButtonVariant.ghost,
                            size: JcfButtonSize.small,
                            expand: false,
                            onPressed: _configFor(data).matchesDefaults(data)
                                ? null
                                : () => setState(
                                    () => _config =
                                        ShareCardConfiguration.defaults(data),
                                  ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: data == null
                  ? (async.hasError
                        ? _ErrorView(
                            notFound: async.error is InspirationNotFound,
                            onRetry: () => ref.invalidate(
                              shareCardDataProvider(widget.identifier),
                            ),
                          )
                        : const Center(child: CircularProgressIndicator()))
                  : data.sharingAllowed
                  ? _buildComposer(context, t, data)
                  : _ProhibitedView(message: t.sharingNotAllowed),
            ),
          ],
        ),
      ),
      bottomNavigationBar: !composing
          ? null
          : _ActionBar(
              saving: _saving,
              sharing: _sharing,
              onSave: () => _save(data),
              onShare: () => _share(data),
            ),
    );
  }

  Widget _buildComposer(
    BuildContext context,
    AppLocalizations t,
    ShareCardData data,
  ) {
    final config = _configFor(data);
    final template = data.templateById(config.templateId);
    final available = data.templates
        .where((x) => x.supports(config.format))
        .toList();
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width >= 600 ? (width - 560) / 2 : JcfSpacing.gutter;
    // A square preview is at most 300 wide; a story keeps the same height
    // budget a little taller, so the controls stay in reach.
    final side = (width - 40).clamp(160.0, _previewSide);
    final previewScale = config.format == ShareCardFormat.square
        ? side / config.format.exportSize.width
        : (side * 1.25) / config.format.exportSize.height;

    final preview = Center(
      child: Semantics(
        label: t.shareCardPreviewLabel(
          _templateName(t, template),
          config.format == ShareCardFormat.square
              ? t.formatSquare
              : t.formatStory,
          switch (config.alignment) {
            ShareCardTextAlignment.start => t.alignStart,
            ShareCardTextAlignment.center => t.alignCenter,
            ShareCardTextAlignment.end => t.alignEnd,
          },
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            boxShadow: JcfShadows.s2,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: ShareCardCanvas(
              data: data,
              config: config,
              scale: previewScale,
            ),
          ),
        ),
      ),
    );

    final controls = <Widget>[
      // --- format ---
      Semantics(
        label: t.shareCardFormatLabel,
        container: true,
        child: JcfSegmented<ShareCardFormat>(
          segments: [
            (ShareCardFormat.square, t.formatSquare),
            (ShareCardFormat.story, t.formatStory),
          ],
          selected: config.format,
          onChanged: (format) => _setFormat(data, format),
        ),
      ),
      const SizedBox(height: 16),

      // --- style ---
      _SectionLabel(t.shareCardStyle),
      const SizedBox(height: 8),
      _StyleRow(
        tiles: [
          for (final template in available)
            _StyleSwatch(
              // "Light" is both a style and a text colour; the key and
              // the section heading keep them distinguishable.
              key: ValueKey('template-${template.id}'),
              template: template,
              photoUrl: data.photoUrl,
              format: config.format,
              label: _templateName(t, template),
              selected: template.id == config.templateId,
              onTap: () => _setTemplate(data, template),
            ),
        ],
      ),
      const SizedBox(height: 10),

      // --- branding ---
      _SwitchRow(
        key: const ValueKey('share-card-branding'),
        label: t.showLogoAndWebsite,
        value: _brandingOn(data, config),
        onChanged: (on) => _setBranding(data, on),
      ),

      // --- more options (D-101) ---
      _MoreOptionsHeader(
        open: _moreOpen,
        onTap: () => setState(() => _moreOpen = !_moreOpen),
      ),
      AnimatedSize(
        duration: const Duration(milliseconds: 200),
        alignment: AlignmentDirectional.topStart,
        child: !_moreOpen
            ? const SizedBox(width: double.infinity)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 6),
                  _SectionLabel(t.textAlignment),
                  const SizedBox(height: 8),
                  JcfSegmented<ShareCardTextAlignment>(
                    segments: [
                      (ShareCardTextAlignment.start, t.alignStart),
                      (ShareCardTextAlignment.center, t.alignCenter),
                      (ShareCardTextAlignment.end, t.alignEnd),
                    ],
                    selected: config.alignment,
                    onChanged: (value) =>
                        _update(data, (c) => c.copyWith(alignment: value)),
                  ),
                  // The photo design is always dark words on white.
                  if (!data.templateById(config.templateId).isPhoto) ...[
                    const SizedBox(height: 14),
                    _SectionLabel(t.textColor),
                    const SizedBox(height: 8),
                    JcfSegmented<ShareCardTextColorMode>(
                      segments: [
                        (ShareCardTextColorMode.light, t.textLight),
                        (ShareCardTextColorMode.dark, t.textDark),
                      ],
                      selected: config.textColor,
                      onChanged: (value) =>
                          _update(data, (c) => c.copyWith(textColor: value)),
                    ),
                  ],
                  const SizedBox(height: 14),
                  _SectionLabel(t.textSize),
                  const SizedBox(height: 8),
                  JcfSegmented<ShareCardTextSize>(
                    segments: [
                      (ShareCardTextSize.small, t.sizeSmall),
                      (ShareCardTextSize.medium, t.sizeMedium),
                      (ShareCardTextSize.large, t.sizeLarge),
                    ],
                    selected: config.textSize,
                    onChanged: (value) =>
                        _update(data, (c) => c.copyWith(textSize: value)),
                  ),
                  const SizedBox(height: 6),
                  _SwitchRow(
                    key: const ValueKey('share-card-show-source'),
                    label: t.showSource,
                    value: config.showSource,
                    // Nothing to show when there is no attribution.
                    onChanged: data.hasSource
                        ? (v) => _update(data, (c) => c.copyWith(showSource: v))
                        : null,
                  ),
                  _SwitchRow(
                    key: const ValueKey('share-card-show-logo'),
                    label: t.showLogo,
                    value: config.showLogo,
                    onChanged: (v) =>
                        _update(data, (c) => c.copyWith(showLogo: v)),
                  ),
                  _SwitchRow(
                    key: const ValueKey('share-card-show-website'),
                    label: t.showWebsite,
                    value: config.showWebsite,
                    onChanged: data.websiteLabel.isEmpty
                        ? null
                        : (v) =>
                              _update(data, (c) => c.copyWith(showWebsite: v)),
                  ),
                ],
              ),
      ),
    ];

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 18),
          sliver: SliverToBoxAdapter(child: preview),
        ),
        // The white sheet: its controls, then white to the bottom when the
        // controls need less room than the screen has.
        SliverToBoxAdapter(
          child: Container(
            padding: EdgeInsets.fromLTRB(horizontal, 18, horizontal, 8),
            decoration: const BoxDecoration(
              color: JcfColors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(JcfRadii.xl),
              ),
              boxShadow: JcfShadows.sheet,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: controls,
            ),
          ),
        ),
        const SliverFillRemaining(
          hasScrollBody: false,
          child: ColoredBox(color: JcfColors.white),
        ),
      ],
    );
  }

  /// Built-in designs in the reader's language; ones staff added by the
  /// name they gave.
  String _templateName(AppLocalizations t, ShareCardTemplate template) =>
      switch (template.id) {
        'cosmic' => t.templateCosmic,
        'dawn' => t.templateDawn,
        'stillness' => t.templateStillness,
        'light' => t.templateLight,
        photoTemplateId => t.templatePhoto,
        _ => template.name.isNotEmpty ? template.name : t.templateCosmic,
      };
}

/// The style tiles: up to five share the width equally; with more (staff
/// can add designs) they keep a readable width and the row scrolls.
class _StyleRow extends StatelessWidget {
  const _StyleRow({required this.tiles});

  final List<Widget> tiles;

  static const _fitting = 5;
  static const _scrollingWidth = 76.0;

  @override
  Widget build(BuildContext context) {
    final spaced = <Widget>[
      for (var i = 0; i < tiles.length; i++) ...[
        if (i > 0) const SizedBox(width: 10),
        tiles.length <= _fitting
            ? Expanded(child: tiles[i])
            : SizedBox(width: _scrollingWidth, child: tiles[i]),
      ],
    ];
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: spaced,
    );
    if (tiles.length <= _fitting) return row;
    return SingleChildScrollView(
      key: const ValueKey('share-card-styles-scroll'),
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: row,
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: JcfText.small.copyWith(
        fontWeight: FontWeight.w700,
        color: JcfColors.ink900,
      ),
    ),
  );
}

/// One of the four equal style tiles: the template's own artwork in a
/// 54-high rounded swatch, ringed when chosen.
class _StyleSwatch extends StatelessWidget {
  const _StyleSwatch({
    super.key,
    required this.template,
    required this.photoUrl,
    required this.format,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final ShareCardTemplate template;
  final String? photoUrl;
  final ShareCardFormat format;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final background =
        template.backgroundFor(ShareCardFormat.square) ??
        template.backgroundFor(format);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(JcfRadii.sm),
        child: Column(
          children: [
            Container(
              height: 54,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(JcfRadii.sm),
                border: Border.all(
                  color: selected ? JcfColors.blue600 : JcfColors.line,
                  width: selected ? 2.5 : 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(JcfRadii.sm - 1),
                child: template.isPhoto && photoUrl != null
                    ? Image(
                        image: shareCardPhoto(photoUrl!),
                        fit: BoxFit.cover,
                        width: double.infinity,
                        alignment: const Alignment(0, -0.35),
                        excludeFromSemantics: true,
                        errorBuilder: (_, _, _) =>
                            const ColoredBox(color: JcfColors.sky100),
                      )
                    : background == null
                    ? const ColoredBox(color: JcfColors.sky100)
                    : Image(
                        image: background,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        excludeFromSemantics: true,
                        errorBuilder: (_, _, _) =>
                            const ColoredBox(color: JcfColors.sky100),
                      ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: JcfText.meta.copyWith(
                fontWeight: FontWeight.w600,
                color: JcfColors.ink700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A label with a [JcfSwitch] at its end; the whole row toggles.
class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    return InkWell(
      onTap: enabled ? () => onChanged!(!value) : null,
      borderRadius: BorderRadius.circular(JcfRadii.sm),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
        child: Row(
          children: [
            Expanded(
              child: ExcludeSemantics(
                child: Text(
                  label,
                  style: JcfText.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: enabled ? JcfColors.ink900 : JcfColors.ink400,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            JcfSwitch(
              value: value && enabled,
              onChanged: onChanged,
              semanticsLabel: label,
            ),
          ],
        ),
      ),
    );
  }
}

/// The collapsed "More options" row (D-101).
class _MoreOptionsHeader extends StatelessWidget {
  const _MoreOptionsHeader({required this.open, required this.onTap});

  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      expanded: open,
      label: t.moreOptions,
      excludeSemantics: true,
      child: InkWell(
        key: const ValueKey('share-card-more-options'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(JcfRadii.sm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  t.moreOptions,
                  style: JcfText.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: JcfColors.blue700,
                  ),
                ),
              ),
              AnimatedRotation(
                turns: open ? 0.5 : 0,
                duration: const Duration(milliseconds: 200),
                child: const Icon(
                  Icons.expand_more_rounded,
                  color: JcfColors.blue700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.saving,
    required this.sharing,
    required this.onSave,
    required this.onShare,
  });

  final bool saving;
  final bool sharing;
  final VoidCallback onSave;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final busy = saving || sharing;
    return ColoredBox(
      color: JcfColors.white,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          // A column so the bar takes its buttons' height, not the screen's.
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AdaptiveButtonRow(
                children: [
                  JcfButton(
                    label: t.saveImage,
                    icon: Icons.download_rounded,
                    variant: JcfButtonVariant.soft,
                    loading: saving,
                    // Disabled while either action runs: no double render.
                    onPressed: busy ? null : onSave,
                  ),
                  JcfButton(
                    label: t.shareLabel,
                    icon: Icons.share_rounded,
                    loading: sharing,
                    onPressed: busy ? null : onShare,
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

class _ProhibitedView extends StatelessWidget {
  const _ProhibitedView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 24),
      children: [
        const Center(child: JcfIconTile(icon: Icons.lock_rounded, size: 72)),
        const SizedBox(height: 16),
        Text(message, textAlign: TextAlign.center, style: JcfText.body),
        const SizedBox(height: 16),
        JcfButton(label: t.backToHome, onPressed: () => context.go('/home')),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.notFound, required this.onRetry});

  final bool notFound;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 24),
      children: [
        const Center(
          child: JcfIconTile(icon: Icons.cloud_off_rounded, size: 72),
        ),
        const SizedBox(height: 16),
        Text(
          notFound ? t.inspirationUnavailable : t.genericError,
          textAlign: TextAlign.center,
          style: JcfText.body,
        ),
        const SizedBox(height: 16),
        notFound
            ? JcfButton(
                label: t.backToHome,
                onPressed: () => context.go('/home'),
              )
            : JcfButton(label: t.retryLabel, onPressed: onRetry),
      ],
    );
  }
}
