import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_ui/jcf_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/launch.dart';
import '../../l10n/app_localizations.dart';
import 'payment_models.dart';
import 'payment_services.dart';

/// Paystack checkout (design 7.18): Paystack's own hosted page inside the
/// app. JCF never sees the card or the PIN. The page closes itself when it
/// reaches the server's callback URL; Close (or back) closes it without
/// paying anything being assumed.

/// What the page asks to open, as the checkout treats it.
enum CheckoutNavigation {
  /// Load it here.
  allow,

  /// The callback URL: Paystack is done; close.
  returned,

  /// Not a web page (a bank or wallet app, a phone number): hand it to
  /// the phone.
  external,
}

String _path(String path) =>
    path.endsWith('/') ? path.substring(0, path.length - 1) : path;

/// Whether [url] is the [callbackUrl] (its query, e.g. Paystack's
/// `?reference=`, ignored).
bool isCheckoutReturn(String url, String callbackUrl) {
  if (callbackUrl.isEmpty) return false;
  final u = Uri.tryParse(url);
  final c = Uri.tryParse(callbackUrl);
  if (u == null || c == null || u.host.isEmpty) return false;
  return u.scheme == c.scheme &&
      u.host == c.host &&
      u.port == c.port &&
      _path(u.path) == _path(c.path);
}

CheckoutNavigation checkoutNavigation(String url, String callbackUrl) {
  if (isCheckoutReturn(url, callbackUrl)) return CheckoutNavigation.returned;
  final scheme = Uri.tryParse(url)?.scheme ?? '';
  if (scheme == 'http' ||
      scheme == 'https' ||
      scheme == 'about' ||
      scheme == 'data' ||
      scheme == 'blob') {
    return CheckoutNavigation.allow;
  }
  return CheckoutNavigation.external;
}

/// Draws the page at [url]. [onNavigation] is asked before every
/// main-frame load (false: don't load it); [onProgress] gets 0–100.
typedef CheckoutViewBuilder =
    Widget Function(
      BuildContext context, {
      required Uri url,
      required bool Function(String url) onNavigation,
      required ValueChanged<int> onProgress,
    });

/// The real web view. Tests override [checkoutViewBuilderProvider].
Widget webViewCheckoutView(
  BuildContext context, {
  required Uri url,
  required bool Function(String url) onNavigation,
  required ValueChanged<int> onProgress,
}) => _CheckoutWebView(
  url: url,
  onNavigation: onNavigation,
  onProgress: onProgress,
);

final checkoutViewBuilderProvider = Provider<CheckoutViewBuilder>(
  (_) => webViewCheckoutView,
);

class _CheckoutWebView extends StatefulWidget {
  const _CheckoutWebView({
    required this.url,
    required this.onNavigation,
    required this.onProgress,
  });

  final Uri url;
  final bool Function(String url) onNavigation;
  final ValueChanged<int> onProgress;

  @override
  State<_CheckoutWebView> createState() => _CheckoutWebViewState();
}

class _CheckoutWebViewState extends State<_CheckoutWebView> {
  late final WebViewController _controller = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setNavigationDelegate(
      NavigationDelegate(
        onProgress: widget.onProgress,
        onNavigationRequest: (request) => widget.onNavigation(request.url)
            ? NavigationDecision.navigate
            : NavigationDecision.prevent,
        // A redirect some platforms do not ask about first.
        onUrlChange: (change) {
          final url = change.url;
          if (url != null) widget.onNavigation(url);
        },
      ),
    )
    ..loadRequest(widget.url);

  @override
  Widget build(BuildContext context) => WebViewWidget(controller: _controller);
}

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key, required this.checkout});

  final PaymentCheckout checkout;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  int _progress = 0;
  bool _done = false;

  void _finish(CheckoutResult result) {
    if (_done || !mounted) return;
    _done = true;
    Navigator.of(context).pop(result);
  }

  bool _onNavigation(String url) {
    switch (checkoutNavigation(url, widget.checkout.callbackUrl)) {
      case CheckoutNavigation.returned:
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _finish(CheckoutResult.returned),
        );
        return false;
      case CheckoutNavigation.external:
        openExternalUrl(url);
        return false;
      case CheckoutNavigation.allow:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final url = Uri.parse(widget.checkout.authorizationUrl);
    final builder = ref.watch(checkoutViewBuilderProvider);
    return Scaffold(
      backgroundColor: JcfColors.sky100,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: JcfCard(
                padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 12, 4),
                radius: 14,
                child: Row(
                  children: [
                    JcfIconButton(
                      key: const ValueKey('checkout-close'),
                      icon: Icons.close_rounded,
                      tooltip: t.payCheckoutClose,
                      onPressed: () => _finish(CheckoutResult.closed),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              t.payCheckoutTitle,
                              style: JcfText.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Row(
                              children: [
                                const Icon(
                                  Icons.lock_rounded,
                                  size: 12,
                                  color: JcfColors.greenInk,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    url.host,
                                    style: JcfText.meta,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_progress < 100)
              Semantics(
                label: t.payCheckoutLoading,
                child: LinearProgressIndicator(
                  value: _progress == 0 ? null : _progress / 100,
                  minHeight: 2,
                ),
              ),
            Expanded(
              child: ColoredBox(
                color: JcfColors.white,
                child: builder(
                  context,
                  url: url,
                  onNavigation: _onNavigation,
                  onProgress: (p) {
                    if (mounted) setState(() => _progress = p);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
