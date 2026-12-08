import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../home/home_widgets.dart' show SignInBanner, homeGutter;
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import '../lessons/learn_widgets.dart' show LearnAppBar;
import '../music/music_widgets.dart' show sizeLabel;
import 'wallpaper_preview_screen.dart';
import 'wallpapers_repository.dart';

const wallpapersRoute = '/lessons/wallpapers';

/// The artwork behind a wallpaper that has not loaded.
const wallpaperFallbackAsset =
    'assets/images/splash/splash_cosmic_background.webp';

/// "Cosmic", "Nature"… — the app's own words for the server's categories.
String wallpaperCategoryLabel(
  AppLocalizations t,
  String value, [
  String fallback = '',
]) => switch (value) {
  'cosmic' => t.wallpaperCategoryCosmic,
  'nature' => t.wallpaperCategoryNature,
  'light' => t.wallpaperCategoryLight,
  'symbols' => t.wallpaperCategorySymbols,
  _ => fallback.isEmpty ? value : fallback,
};

enum _Tab { wallpapers, mediaKit }

/// Wallpapers & media kit (design 5.25; D-126): wallpapers for everyone,
/// by category; the media kit — logos, photos and documents for sharing
/// JCF events — for members.
class WallpapersScreen extends ConsumerStatefulWidget {
  const WallpapersScreen({super.key, this.mediaKit = false});

  /// Opens on the media kit.
  final bool mediaKit;

  @override
  ConsumerState<WallpapersScreen> createState() => _WallpapersScreenState();
}

class _WallpapersScreenState extends ConsumerState<WallpapersScreen> {
  late _Tab _tab = widget.mediaKit ? _Tab.mediaKit : _Tab.wallpapers;
  String? _category;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final gutter = homeGutter(context);
    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LearnAppBar(
              title: t.wallpapersTitle,
              onBack: () =>
                  context.canPop() ? context.pop() : context.go('/lessons'),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 12),
              child: JcfSegmented<_Tab>(
                segments: [
                  (_Tab.wallpapers, t.wallpapersTab),
                  (_Tab.mediaKit, t.mediaKitTab),
                ],
                selected: _tab,
                onChanged: (tab) => setState(() => _tab = tab),
              ),
            ),
            Expanded(
              child: _tab == _Tab.wallpapers
                  ? _wallpapers(context, t, gutter)
                  : _MediaKit(gutter: gutter),
            ),
          ],
        ),
      ),
    );
  }

  Widget _wallpapers(BuildContext context, AppLocalizations t, double gutter) {
    final async = ref.watch(wallpapersProvider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => ListView(
        children: [
          LearningPlaceholder(
            icon: Icons.wifi_off_rounded,
            title: t.wallpapersLoadFailed,
            body: t.learnErrorBody,
            actionLabel: t.learnRetryLoad,
            onAction: () => ref.invalidate(wallpapersProvider),
          ),
        ],
      ),
      data: (page) {
        final shown = _category == null
            ? page.wallpapers
            : page.wallpapers.where((w) => w.category == _category).toList();
        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth - gutter * 2;
            // Three across on a phone; two when text is large or the
            // screen narrow, so titles stay readable.
            final scale = MediaQuery.textScalerOf(context).scale(1);
            final columns = width >= 520
                ? 4
                : (width < 300 || scale > 1.3)
                ? 2
                : 3;
            final tileWidth = (width - 8 * (columns - 1)) / columns;
            return RefreshIndicator(
              onRefresh: () async => ref.invalidate(wallpapersProvider),
              child: ListView(
                key: const ValueKey('wallpapers-list'),
                padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 28),
                children: [
                  if (page.categories.length > 1) ...[
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      child: Row(
                        children: [
                          JcfChip(
                            key: const ValueKey('wallpaper-category-all'),
                            label: t.wallpapersAll,
                            selected: _category == null,
                            onTap: () => setState(() => _category = null),
                          ),
                          for (final c in page.categories) ...[
                            const SizedBox(width: 8),
                            JcfChip(
                              key: ValueKey('wallpaper-category-${c.value}'),
                              label: wallpaperCategoryLabel(
                                t,
                                c.value,
                                c.label,
                              ),
                              selected: _category == c.value,
                              onTap: () => setState(() => _category = c.value),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (shown.isEmpty)
                    LearningPlaceholder(
                      compact: true,
                      icon: Icons.wallpaper_rounded,
                      title: t.wallpapersEmpty,
                      body: t.wallpapersEmptyBody,
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 12,
                      children: [
                        for (var i = 0; i < shown.length; i++)
                          _WallpaperTile(
                            key: ValueKey('wallpaper-${shown[i].id}'),
                            wallpaper: shown[i],
                            width: tileWidth,
                            onTap: () => Navigator.of(
                              context,
                            ).push(WallpaperPreviewScreen.route(shown, i)),
                          ),
                      ],
                    ),
                  const SizedBox(height: 14),
                  Semantics(
                    button: true,
                    child: InkWell(
                      key: const ValueKey('wallpapers-media-kit-note'),
                      onTap: () => setState(() => _tab = _Tab.mediaKit),
                      borderRadius: BorderRadius.circular(JcfRadii.md),
                      child: JcfNote(child: Text(t.mediaKitNote)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _WallpaperTile extends StatelessWidget {
  const _WallpaperTile({
    super.key,
    required this.wallpaper,
    required this.width,
    required this.onTap,
  });

  final Wallpaper wallpaper;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return SizedBox(
      width: width,
      child: Semantics(
        button: true,
        label: t.wallpaperOpen(wallpaper.title),
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: RemoteImage(
                  url: wallpaper.thumbnailUrl,
                  asset: wallpaperFallbackAsset,
                  width: width,
                  height: width * 1.63,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                wallpaper.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: JcfText.meta.copyWith(
                  fontWeight: FontWeight.w600,
                  color: JcfColors.ink900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The media kit: members only (D-126).
class _MediaKit extends ConsumerWidget {
  const _MediaKit({required this.gutter});

  final double gutter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final padding = EdgeInsets.fromLTRB(gutter, 0, gutter, 28);
    if (!ref.watch(isLoggedInProvider)) {
      return ListView(
        padding: padding,
        children: [
          JcfNote(child: Text(t.mediaKitNote)),
          const SizedBox(height: 12),
          SignInBanner(
            key: const ValueKey('media-kit-sign-in'),
            title: t.mediaKitSignInTitle,
            sub: t.mediaKitSignInBody,
            cta: t.signIn,
          ),
        ],
      );
    }
    final async = ref.watch(mediaKitProvider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => ListView(
        padding: padding,
        children: [
          if (error is MediaKitDenied)
            JcfNote(
              key: const ValueKey('media-kit-members-only'),
              icon: Icons.lock_outline_rounded,
              child: Text(t.mediaKitMembersOnly),
            )
          else
            LearningPlaceholder(
              icon: Icons.wifi_off_rounded,
              title: t.mediaKitLoadFailed,
              body: t.learnErrorBody,
              actionLabel: t.learnRetryLoad,
              onAction: () => ref.invalidate(mediaKitProvider),
            ),
        ],
      ),
      data: (assets) => ListView(
        key: const ValueKey('media-kit-list'),
        padding: padding,
        children: [
          if (assets.isEmpty)
            LearningPlaceholder(
              compact: true,
              icon: Icons.perm_media_outlined,
              title: t.mediaKitEmpty,
              body: t.mediaKitNote,
            )
          else
            for (final asset in assets)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _AssetRow(asset: asset),
              ),
        ],
      ),
    );
  }
}

class _AssetRow extends ConsumerWidget {
  const _AssetRow({required this.asset});

  final MediaKitAsset asset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final (IconData icon, JcfTone tone, String kind) = switch (asset.kind) {
      'photo' => (Icons.photo_outlined, JcfTone.teal, t.mediaKitPhoto),
      'document' => (
        Icons.description_outlined,
        JcfTone.orange,
        t.mediaKitDocument,
      ),
      _ => (Icons.auto_awesome_outlined, JcfTone.purple, t.mediaKitLogo),
    };
    final meta = [
      kind,
      if ((asset.sizeBytes ?? 0) > 0) sizeLabel(context, asset.sizeBytes!),
    ].join(' · ');
    return JcfCard(
      key: ValueKey('media-kit-${asset.id}'),
      padding: const EdgeInsets.all(12),
      onTap: asset.fileUrl.isEmpty
          ? null
          : () async {
              final messenger = ScaffoldMessenger.of(context);
              final opened = await ref
                  .read(wallpaperGalleryProvider)
                  .open(asset.fileUrl);
              if (!opened) {
                messenger
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(t.genericError)));
              }
            },
      child: Semantics(
        button: true,
        label: t.mediaKitOpen(asset.title),
        value: meta,
        excludeSemantics: true,
        child: Row(
          children: [
            JcfIconTile(icon: icon, tone: tone, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    asset.title,
                    style: JcfText.title.copyWith(fontSize: 14),
                  ),
                  if (asset.description.isNotEmpty)
                    Text(asset.description, style: JcfText.small),
                  Text(meta, style: JcfText.meta),
                ],
              ),
            ),
            const Icon(Icons.open_in_new_rounded, color: JcfColors.ink400),
          ],
        ),
      ),
    );
  }
}
