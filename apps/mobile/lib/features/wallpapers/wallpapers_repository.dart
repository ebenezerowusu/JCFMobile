import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/providers.dart';
import '../auth/auth_controller.dart';

/// Wallpapers & media kit (designs 5.25, 5.26; D-126).

/// The sizes staff upload, in the preview's order.
const wallpaperSizes = ['phone', 'tablet', 'desktop'];

@immutable
class WallpaperImage {
  const WallpaperImage({required this.url, this.width, this.height});

  final String url;
  final int? width;
  final int? height;

  factory WallpaperImage.fromJson(Map<String, dynamic> json) => WallpaperImage(
    url: json['url'] as String? ?? '',
    width: json['width'] as int?,
    height: json['height'] as int?,
  );
}

@immutable
class Wallpaper {
  const Wallpaper({
    required this.id,
    required this.title,
    this.category = 'cosmic',
    this.audience = 'public',
    this.thumbnailUrl = '',
    this.sizes = const {},
  });

  final int id;
  final String title;
  final String category;
  final String audience;
  final String thumbnailUrl;

  /// phone / tablet / desktop → image; only the sizes staff uploaded.
  final Map<String, WallpaperImage> sizes;

  /// The sizes this wallpaper has, in the preview's order.
  List<String> get availableSizes => [
    for (final s in wallpaperSizes)
      if ((sizes[s]?.url ?? '').isNotEmpty) s,
  ];

  factory Wallpaper.fromJson(Map<String, dynamic> json) {
    final raw = json['sizes'] as Map<String, dynamic>? ?? const {};
    return Wallpaper(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? 'cosmic',
      audience: json['audience'] as String? ?? 'public',
      thumbnailUrl: json['thumbnail_url'] as String? ?? '',
      sizes: {
        for (final e in raw.entries)
          if (e.value is Map<String, dynamic>)
            e.key: WallpaperImage.fromJson(e.value as Map<String, dynamic>),
      },
    );
  }
}

@immutable
class WallpaperCategory {
  const WallpaperCategory({
    required this.value,
    this.label = '',
    this.count = 0,
  });

  final String value;

  /// The server's English label; the app shows its own translation of
  /// known categories and falls back to this.
  final String label;
  final int count;
}

@immutable
class WallpaperPage {
  const WallpaperPage({
    this.categories = const [],
    this.wallpapers = const [],
    this.mediaKitAllowed = false,
  });

  final List<WallpaperCategory> categories;
  final List<Wallpaper> wallpapers;
  final bool mediaKitAllowed;

  factory WallpaperPage.fromJson(Map<String, dynamic> json) => WallpaperPage(
    categories: [
      for (final row in (json['categories'] as List? ?? const []))
        WallpaperCategory(
          value: (row as Map<String, dynamic>)['value'] as String? ?? '',
          label: row['label'] as String? ?? '',
          count: row['count'] as int? ?? 0,
        ),
    ],
    wallpapers: [
      for (final row in (json['results'] as List? ?? const []))
        Wallpaper.fromJson(row as Map<String, dynamic>),
    ],
    mediaKitAllowed: json['media_kit_allowed'] as bool? ?? false,
  );
}

@immutable
class MediaKitAsset {
  const MediaKitAsset({
    required this.id,
    required this.title,
    this.description = '',
    this.kind = 'logo',
    this.fileUrl = '',
    this.thumbnailUrl = '',
    this.sizeBytes,
  });

  final int id;
  final String title;
  final String description;

  /// logo | photo | document
  final String kind;
  final String fileUrl;
  final String thumbnailUrl;
  final int? sizeBytes;

  factory MediaKitAsset.fromJson(Map<String, dynamic> json) => MediaKitAsset(
    id: json['id'] as int,
    title: json['title'] as String? ?? '',
    description: json['description'] as String? ?? '',
    kind: json['kind'] as String? ?? 'logo',
    fileUrl: json['file_url'] as String? ?? '',
    thumbnailUrl: json['thumbnail_url'] as String? ?? '',
    sizeBytes: json['size_bytes'] as int?,
  );
}

/// The media kit is members-only (D-126): a reader who is not one.
class MediaKitDenied implements Exception {
  const MediaKitDenied();
}

class WallpapersRepository {
  WallpapersRepository(this._dio);

  final Dio _dio;

  Future<WallpaperPage> wallpapers() async {
    final res = await _dio.get<Map<String, dynamic>>('wallpapers/');
    return WallpaperPage.fromJson(res.data ?? const {});
  }

  /// Throws [MediaKitDenied] for a reader who may not open it.
  Future<List<MediaKitAsset>> mediaKit() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('media-kit/');
      return [
        for (final row in (res.data?['results'] as List? ?? const []))
          MediaKitAsset.fromJson(row as Map<String, dynamic>),
      ];
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 401 || code == 403) throw const MediaKitDenied();
      rethrow;
    }
  }
}

final wallpapersRepositoryProvider = Provider<WallpapersRepository>(
  (ref) => WallpapersRepository(ref.watch(dioProvider)),
);

/// Re-fetched when auth changes: members see members' wallpapers too.
final wallpapersProvider = FutureProvider.autoDispose<WallpaperPage>((ref) {
  ref.watch(authControllerProvider);
  return ref.watch(wallpapersRepositoryProvider).wallpapers();
});

/// Empty for a guest without asking: the screen shows sign-in instead.
final mediaKitProvider = FutureProvider.autoDispose<List<MediaKitAsset>>((
  ref,
) async {
  if (!ref.watch(isLoggedInProvider)) throw const MediaKitDenied();
  return ref.watch(wallpapersRepositoryProvider).mediaKit();
});

// ---------------------------------------------------------------------------
// Saving and sharing (5.26)
// ---------------------------------------------------------------------------

enum GallerySaveResult { saved, denied, failed }

/// Saves to Photos and shares; behind the app's own contract so tests
/// never reach a plugin.
abstract class WallpaperGallery {
  Future<GallerySaveResult> saveImage(String url, String name);
  Future<bool> shareImage(String url, String name);

  /// Opens a media-kit file in the system viewer.
  Future<bool> open(String url);
}

class DeviceWallpaperGallery implements WallpaperGallery {
  // A plain client: these are public R2 files, not API calls.
  final _dio = Dio();

  Future<Uint8List> _bytes(String url) async {
    final res = await _dio.get<List<int>>(
      url,
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(res.data ?? const []);
  }

  @override
  Future<GallerySaveResult> saveImage(String url, String name) async {
    try {
      // Asked when the reader saves, never on opening the preview.
      if (!await Gal.hasAccess(toAlbum: true) &&
          !await Gal.requestAccess(toAlbum: true)) {
        return GallerySaveResult.denied;
      }
      await Gal.putImageBytes(await _bytes(url), name: name);
      return GallerySaveResult.saved;
    } on GalException catch (e) {
      return e.type == GalExceptionType.accessDenied
          ? GallerySaveResult.denied
          : GallerySaveResult.failed;
    } catch (_) {
      return GallerySaveResult.failed;
    }
  }

  @override
  Future<bool> shareImage(String url, String name) async {
    try {
      final bytes = await _bytes(url);
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(bytes, name: '$name.jpg', mimeType: 'image/jpeg'),
          ],
        ),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}

final wallpaperGalleryProvider = Provider<WallpaperGallery>(
  (ref) => DeviceWallpaperGallery(),
);
