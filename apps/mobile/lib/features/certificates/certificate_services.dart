import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';

/// The device side of certificates (6.21, 6.22) — the share sheet, Photos,
/// the clipboard and the camera — behind the app's own contracts so tests
/// never reach a plugin.

// ---------------------------------------------------------------------------
// Download, save and share (6.21)
// ---------------------------------------------------------------------------

enum CertificateSaveResult { saved, denied, failed }

/// Draws the certificate card as a PNG. Only called when the reader asks
/// to save or share the image.
typedef CertificateImage = Future<Uint8List> Function();

abstract class CertificateSharing {
  /// Hands the PDF to the system share sheet, where "Save to Files",
  /// print, mail and the rest live (D-196). True when the reader picked
  /// somewhere.
  Future<bool> sharePdf(Uint8List bytes, String fileName);

  /// Saves the card to Photos, asking for access only now.
  Future<CertificateSaveResult> saveImage(CertificateImage image, String name);

  /// The card image and the verification link, through the share sheet.
  Future<bool> shareImage(CertificateImage image, String name, String text);

  /// Just the verification link, through the share sheet.
  Future<bool> shareLink(String text);

  Future<void> copy(String text);
}

class DeviceCertificateSharing implements CertificateSharing {
  const DeviceCertificateSharing();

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
  Future<CertificateSaveResult> saveImage(
    CertificateImage image,
    String name,
  ) async {
    try {
      if (!await Gal.hasAccess(toAlbum: true) &&
          !await Gal.requestAccess(toAlbum: true)) {
        return CertificateSaveResult.denied;
      }
      await Gal.putImageBytes(await image(), name: name);
      return CertificateSaveResult.saved;
    } on GalException catch (e) {
      return e.type == GalExceptionType.accessDenied
          ? CertificateSaveResult.denied
          : CertificateSaveResult.failed;
    } catch (_) {
      return CertificateSaveResult.failed;
    }
  }

  @override
  Future<bool> shareImage(
    CertificateImage image,
    String name,
    String text,
  ) async {
    final bytes = await image();
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(bytes, name: '$name.png', mimeType: 'image/png'),
        ],
        text: text,
      ),
    );
    return _picked(result);
  }

  @override
  Future<bool> shareLink(String text) async =>
      _picked(await SharePlus.instance.share(ShareParams(text: text)));

  @override
  Future<void> copy(String text) =>
      Clipboard.setData(ClipboardData(text: text));
}

final certificateSharingProvider = Provider<CertificateSharing>(
  (ref) => const DeviceCertificateSharing(),
);

// ---------------------------------------------------------------------------
// Scanning (6.22)
// ---------------------------------------------------------------------------

/// Why the camera could not scan. Each has its own words on the scanner
/// page, and the typed-ID fallback is always there.
enum ScannerFailure { permissionDenied, unsupported, other }

/// The live camera that reads QR codes. [onCode] gets each code's raw
/// text; [failure] draws the page's state when the camera cannot run.
abstract class CertificateScanner {
  Widget preview({
    required ValueChanged<String> onCode,
    required Widget Function(BuildContext context, ScannerFailure failure)
    failure,
  });

  /// Opens the app's page in the system settings (camera access).
  Future<bool> openSettings();
}

class DeviceCertificateScanner implements CertificateScanner {
  const DeviceCertificateScanner();

  @override
  Widget preview({
    required ValueChanged<String> onCode,
    required Widget Function(BuildContext context, ScannerFailure failure)
    failure,
  }) => _CameraPreview(onCode: onCode, failure: failure);

  @override
  Future<bool> openSettings() async {
    try {
      return await openAppSettings();
    } catch (_) {
      return false;
    }
  }
}

class _CameraPreview extends StatefulWidget {
  const _CameraPreview({required this.onCode, required this.failure});

  final ValueChanged<String> onCode;
  final Widget Function(BuildContext context, ScannerFailure failure) failure;

  @override
  State<_CameraPreview> createState() => _CameraPreviewState();
}

class _CameraPreviewState extends State<_CameraPreview> {
  // The camera asks for access itself when it starts — only on this
  // page, which the reader opened to scan.
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MobileScanner(
    controller: _controller,
    onDetect: (capture) {
      for (final code in capture.barcodes) {
        final raw = code.rawValue;
        if (raw != null && raw.isNotEmpty) {
          widget.onCode(raw);
          return;
        }
      }
    },
    errorBuilder: (context, error) =>
        widget.failure(context, switch (error.errorCode) {
          MobileScannerErrorCode.permissionDenied =>
            ScannerFailure.permissionDenied,
          MobileScannerErrorCode.unsupported => ScannerFailure.unsupported,
          _ => ScannerFailure.other,
        }),
  );
}

final certificateScannerProvider = Provider<CertificateScanner>(
  (ref) => const DeviceCertificateScanner(),
);
