import 'dart:convert';
import 'dart:io';

import 'package:video_player/video_player.dart';

/// Fetches a WebVTT captions file for `video_player` (D-111).
///
/// Shared by the live player and the teaching video player. A failure
/// means no captions, never no video: anything that goes wrong yields an
/// empty file.
Future<ClosedCaptionFile> loadWebVttCaptions(String url) async {
  final client = HttpClient();
  try {
    final request = await client.getUrl(Uri.parse(url));
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    return WebVTTCaptionFile(response.statusCode == 200 ? body : 'WEBVTT');
  } catch (_) {
    return WebVTTCaptionFile('WEBVTT');
  } finally {
    client.close();
  }
}
