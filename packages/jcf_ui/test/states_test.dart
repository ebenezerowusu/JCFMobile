import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jcf_ui/jcf_ui.dart';

Widget host(Widget child, {double textScale = 1.0, Size? size}) => MaterialApp(
  theme: JcfTheme.light(),
  home: MediaQuery(
    data: MediaQueryData(
      size: size ?? const Size(400, 800),
      textScaler: TextScaler.linear(textScale),
    ),
    child: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

void main() {
  testWidgets('state message shows title, body and both actions', (t) async {
    var primary = 0, secondary = 0;
    await t.pumpWidget(
      host(
        JcfStateMessage(
          icon: Icons.error_outline,
          title: 'We couldn’t load your learning',
          body: 'Check your connection and try again.',
          actionLabel: 'Try again',
          onAction: () => primary++,
          secondaryLabel: 'Report a problem',
          onSecondary: () => secondary++,
        ),
      ),
    );
    expect(find.text('We couldn’t load your learning'), findsOneWidget);
    await t.tap(find.text('Try again'));
    await t.tap(find.text('Report a problem'));
    expect((primary, secondary), (1, 1));
  });

  testWidgets('state message hides actions without callbacks', (t) async {
    await t.pumpWidget(
      host(
        const JcfStateMessage(
          icon: Icons.inbox,
          title: 'Nothing yet',
          actionLabel: 'Browse',
        ),
      ),
    );
    expect(find.text('Browse'), findsNothing);
  });

  testWidgets('loading shows "Still loading…" after the delay', (t) async {
    await t.pumpWidget(
      host(
        const SizedBox(
          height: 700,
          child: JcfLoadingState(
            semanticsLabel: 'Loading',
            slowLabel: 'Still loading…',
          ),
        ),
      ),
    );
    expect(find.text('Still loading…'), findsNothing);
    await t.pump(const Duration(seconds: 5));
    expect(find.text('Still loading…'), findsOneWidget);
  });

  testWidgets('offline banner retries', (t) async {
    var retried = false;
    await t.pumpWidget(
      host(
        JcfOfflineBanner(
          message: 'Offline. Showing a saved copy from 2 hours ago.',
          retryLabel: 'Retry',
          onRetry: () => retried = true,
        ),
      ),
    );
    await t.tap(find.byKey(const ValueKey('jcf-offline-retry')));
    expect(retried, isTrue);
  });

  testWidgets('blocked permission lists steps and offers both ways', (t) async {
    var allow = false, alt = false;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: JcfPermissionPrompt(
            title: 'Camera access is off',
            body: 'Turn it on in Settings.',
            allowLabel: 'Open Settings',
            onAllow: () => allow = true,
            altLabel: 'Choose from photos instead',
            onAlt: () => alt = true,
            blocked: true,
            steps: const ['Open Settings', 'Turn on Camera'],
          ),
        ),
      ),
    );
    expect(find.text('1. Open Settings'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('jcf-permission-allow')));
    await t.tap(find.byKey(const ValueKey('jcf-permission-alt')));
    expect((allow, alt), (true, true));
  });

  testWidgets('download tile announces its action', (t) async {
    var tapped = false;
    await t.pumpWidget(
      host(
        JcfDownloadProgressTile(
          title: 'Breath awareness',
          status: 'Downloading · 64%',
          state: JcfDownloadState.downloading,
          fraction: .64,
          actionIcon: Icons.pause,
          actionLabel: 'Pause download',
          onAction: () => tapped = true,
        ),
      ),
    );
    await t.tap(find.byTooltip('Pause download'));
    expect(tapped, isTrue);
  });

  testWidgets('confirm dialog: safe choice first, true only on confirm', (
    t,
  ) async {
    bool? result;
    await t.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showJcfConfirmDialog(
              context: context,
              title: 'Cancel your place?',
              body: 'Your place will be released.',
              confirmLabel: 'Cancel my place',
              cancelLabel: 'Keep my place',
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    final keep = t.getTopLeft(find.text('Keep my place'));
    final cancel = t.getTopLeft(find.text('Cancel my place'));
    expect(keep.dy, lessThan(cancel.dy));
    await t.tap(find.text('Keep my place'));
    await t.pumpAndSettle();
    expect(result, isFalse);
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel my place'));
    await t.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('share sheet body and success panel render', (t) async {
    var shared = '';
    await t.pumpWidget(
      host(
        Column(
          children: [
            JcfShareSheetBody(
              title: 'Freedom begins within',
              targets: [
                JcfShareTarget(
                  label: 'Copy link',
                  icon: Icons.link,
                  onTap: () => shared = 'copy',
                ),
              ],
              moreLabel: 'More options',
              onMore: () => shared = 'more',
            ),
            JcfSuccessPanel(
              title: 'You’re registered',
              details: const [('Reference', 'JCF-2026-00142')],
              actionLabel: 'View my QR ticket',
              onAction: () {},
            ),
          ],
        ),
      ),
    );
    await t.tap(find.text('Copy link'));
    expect(shared, 'copy');
    expect(find.text('JCF-2026-00142'), findsOneWidget);
  });

  testWidgets('settings switch row toggles from the whole row', (t) async {
    var value = false;
    await t.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, setState) => JcfSettingsGroup(
            title: 'Helping us improve',
            children: [
              JcfSettingsSwitchRow(
                title: 'Crash reports',
                value: value,
                onChanged: (v) => setState(() => value = v),
              ),
            ],
          ),
        ),
      ),
    );
    await t.tap(find.text('Crash reports'));
    await t.pump();
    expect(value, isTrue);
  });

  testWidgets('no overflow at 320 wide with large text', (t) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      host(
        Column(
          children: [
            JcfStateMessage(
              icon: Icons.lock,
              eyebrow: 'Members',
              title: 'For JCF members',
              body: 'This gathering is for members of a JCF centre.',
              actionLabel: 'Sign in',
              onAction: () {},
              secondaryLabel: 'Find a centre to become a member',
              onSecondary: () {},
            ),
            const JcfOfflineBanner(message: 'Offline. Showing a saved copy.'),
            const JcfSettingsRow(
              title: 'Streaming and download quality',
              value: 'Wi-Fi only',
            ),
          ],
        ),
        textScale: 1.6,
        size: const Size(320, 568),
      ),
    );
    expect(t.takeException(), isNull);
  });
}
