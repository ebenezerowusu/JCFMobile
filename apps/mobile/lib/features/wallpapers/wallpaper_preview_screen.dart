import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import 'wallpapers_repository.dart';
import 'wallpapers_screen.dart'
    show wallpaperCategoryLabel, wallpaperFallbackAsset;

/// Wallpaper preview (design 5.26): the wallpaper full screen behind a
/// mock lock-screen clock, a size choice — phone, tablet, desktop — and
/// Save to Photos or Share. The app cannot set a wallpaper itself; the
/// copy says to set it from Photos.
class WallpaperPreviewScreen extends ConsumerStatefulWidget {
  const WallpaperPreviewScreen({
    super.key,
    required this.wallpapers,
    required this.index,
    this.now,
  });

  final List<Wallpaper> wallpapers;
  final int index;

  /// Injectable for tests (the clock overlay).
  final DateTime? now;

  static Route<void> route(List<Wallpaper> wallpapers, int index) =>
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) =>
            WallpaperPreviewScreen(wallpapers: wallpapers, index: index),
      );

  @override
  ConsumerState<WallpaperPreviewScreen> createState() =>
      _WallpaperPreviewScreenState();
}

class _WallpaperPreviewScreenState
    extends ConsumerState<WallpaperPreviewScreen> {
  late final PageController _pages = PageController(initialPage: widget.index);
  late int _index = widget.index;
  String? _size;
  bool _saving = false;
  bool _sharing = false;

  Wallpaper get _wallpaper => widget.wallpapers[_index];

  String _sizeOf(Wallpaper w) {
    final sizes = w.availableSizes;
    if (_size != null && sizes.contains(_size)) return _size!;
    return sizes.isEmpty ? 'phone' : sizes.first;
  }

  String _urlOf(Wallpaper w) {
    final url = w.sizes[_sizeOf(w)]?.url ?? '';
    return url.isEmpty ? w.thumbnailUrl : url;
  }

  String _fileName(Wallpaper w) => 'jcf-wallpaper-${w.id}-${_sizeOf(w)}';

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _snack(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> _save() async {
    final t = AppLocalizations.of(context)!;
    final w = _wallpaper;
    setState(() => _saving = true);
    final result = await ref
        .read(wallpaperGalleryProvider)
        .saveImage(_urlOf(w), _fileName(w));
    if (!mounted) return;
    setState(() => _saving = false);
    _snack(switch (result) {
      GallerySaveResult.saved => t.wallpaperSaved,
      GallerySaveResult.denied => t.permissionDenied,
      GallerySaveResult.failed => t.unableToSave,
    });
  }

  Future<void> _share() async {
    final t = AppLocalizations.of(context)!;
    final w = _wallpaper;
    setState(() => _sharing = true);
    final ok = await ref
        .read(wallpaperGalleryProvider)
        .shareImage(_urlOf(w), _fileName(w));
    if (!mounted) return;
    setState(() => _sharing = false);
    if (!ok) _snack(t.genericError);
  }

  String _sizeLabel(AppLocalizations t, String size) => switch (size) {
    'tablet' => t.wallpaperSizeTablet,
    'desktop' => t.wallpaperSizeDesktop,
    _ => t.wallpaperSizePhone,
  };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = widget.now ?? DateTime.now();
    final w = _wallpaper;
    final sizes = w.availableSizes;
    final media = MediaQuery.sizeOf(context);
    final time = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(now),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    const shadow = [Shadow(color: Color(0x66000000), blurRadius: 12)];

    return Scaffold(
      backgroundColor: JcfColors.cosmic900,
      body: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            key: const ValueKey('wallpaper-pages'),
            controller: _pages,
            itemCount: widget.wallpapers.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (_, i) {
              final page = widget.wallpapers[i];
              return RemoteImage(
                url: _urlOf(page),
                asset: wallpaperFallbackAsset,
                width: media.width,
                height: media.height,
                semanticLabel: t.wallpaperPreviewSemantics(page.title),
              );
            },
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 6, 16, 0),
                    child: Row(
                      children: [
                        JcfIconButton(
                          key: const ValueKey('wallpaper-close'),
                          icon: Icons.close_rounded,
                          tooltip: t.closeLabel,
                          onDark: true,
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                        const Spacer(),
                        Flexible(
                          child: JcfBadge(
                            tone: JcfTone.dark,
                            label: t.wallpaperPosition(
                              wallpaperCategoryLabel(t, w.category),
                              _index + 1,
                              widget.wallpapers.length,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // A mock lock screen, so the reader sees how it sits.
                  Expanded(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: ExcludeSemantics(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 28),
                            child: Column(
                              children: [
                                Text(
                                  DateFormat.MMMMEEEEd(locale).format(now),
                                  textAlign: TextAlign.center,
                                  style: JcfText.body.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    shadows: shadow,
                                  ),
                                ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    time,
                                    style: JcfText.display.copyWith(
                                      color: Colors.white,
                                      fontSize: 72,
                                      fontWeight: FontWeight.w700,
                                      shadows: shadow,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: constraints.maxHeight * 0.75,
                    ),
                    child: SingleChildScrollView(
                      child: Container(
                        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.96),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              w.title,
                              textAlign: TextAlign.center,
                              style: JcfText.title,
                            ),
                            if (sizes.length > 1) ...[
                              const SizedBox(height: 10),
                              JcfSegmented<String>(
                                key: const ValueKey('wallpaper-sizes'),
                                segments: [
                                  for (final s in sizes) (s, _sizeLabel(t, s)),
                                ],
                                selected: _sizeOf(w),
                                onChanged: (s) => setState(() => _size = s),
                              ),
                            ],
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              alignment: WrapAlignment.center,
                              children: [
                                JcfButton(
                                  key: const ValueKey('wallpaper-share'),
                                  label: t.shareLabel,
                                  icon: Icons.ios_share_rounded,
                                  variant: JcfButtonVariant.soft,
                                  expand: false,
                                  loading: _sharing,
                                  onPressed: _sharing ? null : _share,
                                ),
                                JcfButton(
                                  key: const ValueKey('wallpaper-save'),
                                  label: t.wallpaperSaveToPhotos,
                                  icon: Icons.download_rounded,
                                  expand: false,
                                  loading: _saving,
                                  onPressed: _saving ? null : _save,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              t.wallpaperSetFromPhotos,
                              textAlign: TextAlign.center,
                              style: JcfText.meta,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
