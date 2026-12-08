import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:screen_brightness/screen_brightness.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

// Add to calendar (7.22) moved to the shared helper, used by events too.
export '../../core/device_calendar.dart';

/// The device side of My registrations (7.22–7.28) — the screen's
/// brightness, the offline card store, maps, the share sheet and the
/// calendar — behind
/// the app's own contracts so tests never reach a plugin.

// ---------------------------------------------------------------------------
// Brightness (7.23)
// ---------------------------------------------------------------------------

/// Raises the screen to full brightness while the QR cards are open, so
/// the gate scanner reads them, and gives it back after.
abstract class CardBrightness {
  Future<void> raise();
  Future<void> restore();
}

class DeviceCardBrightness implements CardBrightness {
  const DeviceCardBrightness();

  @override
  Future<void> raise() async {
    try {
      await ScreenBrightness.instance.setApplicationScreenBrightness(1);
    } catch (_) {
      // Unsupported here: the cards still show.
    }
  }

  @override
  Future<void> restore() async {
    try {
      await ScreenBrightness.instance.resetApplicationScreenBrightness();
    } catch (_) {}
  }
}

final cardBrightnessProvider = Provider<CardBrightness>(
  (ref) => const DeviceCardBrightness(),
);

// ---------------------------------------------------------------------------
// Offline cards (7.23)
// ---------------------------------------------------------------------------

/// The confirmed registrations' cards, kept on the device so they open at
/// the gate with no network. The booker holds every card (D-199). Cleared
/// when the session ends.
abstract class RegistrationCardCache {
  Future<Map<String, dynamic>?> read(String reference);
  Future<void> write(String reference, Map<String, dynamic> json);
  Future<void> clear();
}

class HiveRegistrationCardCache implements RegistrationCardCache {
  HiveRegistrationCardCache();

  static const _boxName = 'programme_cards_v1';
  static Future<void>? _ready;

  Future<Box<String>> _box() async {
    _ready ??= Hive.initFlutter();
    await _ready;
    return Hive.isBoxOpen(_boxName)
        ? Hive.box<String>(_boxName)
        : Hive.openBox<String>(_boxName);
  }

  @override
  Future<Map<String, dynamic>?> read(String reference) async {
    final raw = (await _box()).get(reference);
    if (raw == null) return null;
    final decoded = jsonDecode(raw);
    return decoded is Map<String, dynamic> ? decoded : null;
  }

  @override
  Future<void> write(String reference, Map<String, dynamic> json) async =>
      (await _box()).put(reference, jsonEncode(json));

  @override
  Future<void> clear() async {
    await (await _box()).clear();
  }
}

final registrationCardCacheProvider = Provider<RegistrationCardCache>(
  (ref) => HiveRegistrationCardCache(),
);

// ---------------------------------------------------------------------------
// Directions (7.28)
// ---------------------------------------------------------------------------

abstract class DirectionsLauncher {
  /// Opens the maps app with directions to the coordinates, else to a
  /// search for [query]. False when nothing could open it.
  Future<bool> open({double? latitude, double? longitude, String query = ''});
}

class DeviceDirectionsLauncher implements DirectionsLauncher {
  const DeviceDirectionsLauncher();

  /// The maps link for this platform: Apple Maps on iPhone, Google Maps
  /// (app or web) elsewhere.
  static Uri link({
    double? latitude,
    double? longitude,
    String query = '',
    TargetPlatform? platform,
  }) {
    final destination = latitude != null && longitude != null
        ? '$latitude,$longitude'
        : query;
    if ((platform ?? defaultTargetPlatform) == TargetPlatform.iOS) {
      return Uri.https('maps.apple.com', '/', {'daddr': destination});
    }
    return Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': destination,
    });
  }

  @override
  Future<bool> open({
    double? latitude,
    double? longitude,
    String query = '',
  }) async {
    try {
      return await launchUrl(
        link(latitude: latitude, longitude: longitude, query: query),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      return false;
    }
  }
}

final directionsLauncherProvider = Provider<DirectionsLauncher>(
  (ref) => const DeviceDirectionsLauncher(),
);

// ---------------------------------------------------------------------------
// Receipt (7.24)
// ---------------------------------------------------------------------------

abstract class ReceiptSharing {
  /// The PDF through the share sheet, where "Save to Files", print and
  /// mail live (as certificates, D-196). True when the reader picked one.
  Future<bool> sharePdf(Uint8List bytes, String fileName);

  /// The receipt as text through the share sheet.
  Future<bool> shareText(String text);
}

class DeviceReceiptSharing implements ReceiptSharing {
  const DeviceReceiptSharing();

  static bool _picked(ShareResult result) =>
      result.status != ShareResultStatus.dismissed;

  @override
  Future<bool> sharePdf(Uint8List bytes, String fileName) async {
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            bytes,
            name: '$fileName.pdf',
            mimeType: 'application/pdf',
          ),
        ],
        fileNameOverrides: ['$fileName.pdf'],
      ),
    );
    return _picked(result);
  }

  @override
  Future<bool> shareText(String text) async =>
      _picked(await SharePlus.instance.share(ShareParams(text: text)));
}

final receiptSharingProvider = Provider<ReceiptSharing>(
  (ref) => const DeviceReceiptSharing(),
);
