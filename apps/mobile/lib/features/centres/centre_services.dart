import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/providers.dart';
import 'centre_api.dart';
import 'centre_models.dart';

// ---------------------------------------------------------------------------
// API
// ---------------------------------------------------------------------------

class CentreRepository {
  CentreRepository(this._dio);
  final Dio _dio;

  Map<String, String> _near(LatLng? origin) => {
    if (origin != null) 'lat': origin.latitude.toStringAsFixed(3),
    if (origin != null) 'lng': origin.longitude.toStringAsFixed(3),
  };

  /// Every active centre from JIVA (`GET centres`); nearest first when
  /// [origin] is given.
  Future<CentreList> centres({LatLng? origin}) async {
    final res = await _dio.get<List<dynamic>>(
      'centres',
      queryParameters: _near(origin),
    );
    return centreListFromJiva(
      res.data ?? const [],
      sortedByDistance: origin != null,
    );
  }

  /// One centre by JIVA id or slug (`GET centres/<id>`). A number is an
  /// old-API centre, linked from a feature that has not moved yet.
  Future<Centre> centre(String id, {LatLng? origin}) async {
    if (isLegacyCentreId(id)) {
      final res = await _dio.get<Map<String, dynamic>>(
        'centres/$id/',
        queryParameters: _near(origin),
      );
      return Centre.fromJson(res.data!);
    }
    final res = await _dio.get<Map<String, dynamic>>(
      'centres/$id',
      queryParameters: _near(origin),
    );
    return centreFromJiva(res.data!);
  }

  /// The old API's centres, with its ids: the profile's centre choice
  /// still saves to the old profile (until profiles move, D-348).
  Future<List<Centre>> legacyCentres() async {
    final res = await _dio.get<Map<String, dynamic>>('centres/');
    return CentreList.fromJson(res.data!).centres;
  }

  /// Follow (true) or unfollow; returns the new state.
  Future<bool> setFollowing(String id, bool follow) async {
    final path = isLegacyCentreId(id)
        ? 'centres/$id/follow/'
        : 'centres/$id/follow';
    final res = follow
        ? isLegacyCentreId(id)
              ? await _dio.post<Map<String, dynamic>>(path)
              : await _dio.put<Map<String, dynamic>>(path)
        : await _dio.delete<Map<String, dynamic>>(path);
    return res.data?['is_following'] as bool? ?? follow;
  }
}

final centreRepositoryProvider = Provider<CentreRepository>(
  (ref) => CentreRepository(ref.watch(dioProvider)),
);

// ---------------------------------------------------------------------------
// Location ("Near me", 14.1)
// ---------------------------------------------------------------------------

@immutable
class LatLng {
  const LatLng(this.latitude, this.longitude);
  final double latitude;
  final double longitude;
}

enum LocationOutcome { found, denied, deniedForever, serviceOff, failed }

@immutable
class LocationResult {
  const LocationResult(this.outcome, [this.position]);
  final LocationOutcome outcome;
  final LatLng? position;
}

/// The device's position, asked for only when the reader taps "Near me"
/// (design 14 header). A seam so tests never reach the plugin.
abstract interface class LocationService {
  /// Asks for permission if needed, then one approximate position.
  Future<LocationResult> currentPosition();

  /// The phone's settings page, after a permanent refusal.
  Future<bool> openSettings();
}

class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  @override
  Future<LocationResult> currentPosition() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationResult(LocationOutcome.serviceOff);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(LocationOutcome.deniedForever);
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.unableToDetermine) {
        return const LocationResult(LocationOutcome.denied);
      }
      // Coarse on purpose: a city block is enough to sort centres, and
      // it is all the app asks the system for (D-272).
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return LocationResult(
        LocationOutcome.found,
        LatLng(position.latitude, position.longitude),
      );
    } catch (_) {
      return const LocationResult(LocationOutcome.failed);
    }
  }

  @override
  Future<bool> openSettings() async {
    try {
      return await Geolocator.openAppSettings();
    } catch (_) {
      return false;
    }
  }
}

final locationServiceProvider = Provider<LocationService>(
  (ref) => const GeolocatorLocationService(),
);

// ---------------------------------------------------------------------------
// Contact actions and maps apps (14.7–14.9)
// ---------------------------------------------------------------------------

/// The map apps the directions sheet offers (14.8).
enum MapApp { google, apple, waze }

/// Links for [app] to [destination] (coordinates when known, else the
/// address as a search). Universal https links: each opens the app when
/// it is installed and the website otherwise, so no URL schemes are
/// queried.
Uri directionsLink(
  MapApp app, {
  double? latitude,
  double? longitude,
  String query = '',
}) {
  final hasPin = latitude != null && longitude != null;
  final destination = hasPin ? '$latitude,$longitude' : query;
  return switch (app) {
    MapApp.google => Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': destination,
    }),
    MapApp.apple => Uri.https('maps.apple.com', '/', {'daddr': destination}),
    MapApp.waze => Uri.https(
      'waze.com',
      '/ul',
      hasPin ? {'ll': destination, 'navigate': 'yes'} : {'q': destination},
    ),
  };
}

/// Phone numbers keep only digits and a leading +, so a stored number
/// with spaces still dials and nothing else rides along in the URI.
String dialable(String phone) {
  final trimmed = phone.trim();
  final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
  return trimmed.startsWith('+') ? '+$digits' : digits;
}

/// Only https links on the group services' own hosts open (D-48): a link
/// typed into the dashboard is data, not an instruction.
bool isSafeGroupLink(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null || uri.scheme != 'https') return false;
  const hosts = {'chat.whatsapp.com', 'wa.me', 't.me', 'telegram.me'};
  return hosts.contains(uri.host);
}

/// Calls, emails, links and maps — the device side of a centre's page.
abstract interface class CentreLauncher {
  Future<bool> call(String phone);
  Future<bool> email(String address, {String subject = ''});
  Future<bool> openLink(String url);
  Future<bool> directions(
    MapApp app, {
    double? latitude,
    double? longitude,
    String query = '',
  });
  Future<void> copy(String text);
}

class DeviceCentreLauncher implements CentreLauncher {
  const DeviceCentreLauncher();

  Future<bool> _open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> call(String phone) {
    final number = dialable(phone);
    if (number.isEmpty) return Future.value(false);
    return _open(Uri(scheme: 'tel', path: number));
  }

  @override
  Future<bool> email(String address, {String subject = ''}) => _open(
    Uri(
      scheme: 'mailto',
      path: address,
      query: subject.isEmpty ? null : 'subject=${Uri.encodeComponent(subject)}',
    ),
  );

  @override
  Future<bool> openLink(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') return Future.value(false);
    return _open(uri);
  }

  @override
  Future<bool> directions(
    MapApp app, {
    double? latitude,
    double? longitude,
    String query = '',
  }) => _open(
    directionsLink(app, latitude: latitude, longitude: longitude, query: query),
  );

  @override
  Future<void> copy(String text) =>
      Clipboard.setData(ClipboardData(text: text));
}

final centreLauncherProvider = Provider<CentreLauncher>(
  (ref) => const DeviceCentreLauncher(),
);

// ---------------------------------------------------------------------------
// Small device-only memories: the preferred map app, recent searches
// ---------------------------------------------------------------------------

abstract interface class CentrePrefs {
  Future<MapApp?> preferredMapApp();
  Future<void> setPreferredMapApp(MapApp? app);
  Future<List<String>> recentSearches();
  Future<void> addRecentSearch(String query);
}

class SharedCentrePrefs implements CentrePrefs {
  const SharedCentrePrefs();

  static const _mapKey = 'centres.map_app.v1';
  static const _recentKey = 'centres.recent.v1';
  static const maxRecent = 5;

  @override
  Future<MapApp?> preferredMapApp() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final name = prefs.getString(_mapKey);
      return MapApp.values.where((a) => a.name == name).firstOrNull;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> setPreferredMapApp(MapApp? app) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (app == null) {
        await prefs.remove(_mapKey);
      } else {
        await prefs.setString(_mapKey, app.name);
      }
    } catch (_) {}
  }

  @override
  Future<List<String>> recentSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_recentKey);
      if (raw == null) return const [];
      return [
        for (final v in jsonDecode(raw) as List)
          if (v is String) v,
      ];
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> addRecentSearch(String query) async {
    final q = query.trim();
    if (q.length < 2) return;
    final current = await recentSearches();
    final next = [
      q,
      ...current.where((v) => v.toLowerCase() != q.toLowerCase()),
    ].take(maxRecent).toList();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_recentKey, jsonEncode(next));
    } catch (_) {}
  }
}

final centrePrefsProvider = Provider<CentrePrefs>(
  (ref) => const SharedCentrePrefs(),
);
