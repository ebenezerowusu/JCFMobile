import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// The device side of an event page (design 8.3): sharing and opening the
/// joining link, behind the app's own contracts so tests never reach a
/// plugin. Directions reuse the programmes' launcher
/// (`directionsLauncherProvider`); Add to calendar the shared
/// `calendarAdderProvider`.

abstract class EventSharer {
  /// The share sheet with [text]. True when the reader picked a target.
  Future<bool> share(String text);
}

class DeviceEventSharer implements EventSharer {
  const DeviceEventSharer();

  @override
  Future<bool> share(String text) async {
    try {
      final result = await SharePlus.instance.share(ShareParams(text: text));
      return result.status != ShareResultStatus.dismissed;
    } catch (_) {
      return false;
    }
  }
}

final eventSharerProvider = Provider<EventSharer>(
  (ref) => const DeviceEventSharer(),
);

abstract class EventLinkOpener {
  /// Opens [url] outside the app (the meeting app or browser). False when
  /// nothing could.
  Future<bool> open(String url);
}

class DeviceEventLinkOpener implements EventLinkOpener {
  const DeviceEventLinkOpener();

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

final eventLinkOpenerProvider = Provider<EventLinkOpener>(
  (ref) => const DeviceEventLinkOpener(),
);
