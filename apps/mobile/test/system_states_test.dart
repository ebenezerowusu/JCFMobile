import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jcf_ui/jcf_ui.dart';

import 'package:jcf_mobile/core/states/app_states.dart';
import 'package:jcf_mobile/features/support/support_models.dart';

import 'support/settings_fakes.dart';

/// Shared system screens (design 22.1–22.20) and help (22.18–22.20).

void phone(WidgetTester tester, {double width = 390, double height = 900}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// Pumps [child] on a test page that can navigate to the settings routes.
Future<void> host(
  WidgetTester tester,
  Widget child, {
  bool signedIn = false,
  bool student = false,
}) async {
  phone(tester);
  await tester.pumpWidget(
    settingsApp(
      '/test',
      member: signedIn ? aMember(student: student) : null,
      home: SingleChildScrollView(child: child),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> open(
  WidgetTester tester,
  String location, {
  bool signedIn = true,
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    settingsApp(
      location,
      member: signedIn ? aMember() : null,
      textScale: textScale,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetSettings);

  group('22.1–22.4 content states', () {
    testWidgets('empty state shows its one action', (tester) async {
      var tapped = 0;
      await host(
        tester,
        AppEmptyState(
          icon: Icons.school_outlined,
          title: 'You have no active courses',
          body: 'Browse the library.',
          actionLabel: 'Browse Learning',
          onAction: () => tapped++,
        ),
      );
      await tester.tap(find.text('Browse Learning'));
      expect(tapped, 1);
    });

    testWidgets('loading says "Still loading…" after four seconds', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(
        settingsApp(
          '/test',
          home: const SizedBox(height: 800, child: AppLoadingState()),
        ),
      );
      await tester.pump();
      expect(find.text('Still loading…'), findsNothing);
      await tester.pump(const Duration(seconds: 5));
      expect(find.text('Still loading…'), findsOneWidget);
    });

    testWidgets('error state retries and reports with the screen name', (
      tester,
    ) async {
      var retried = 0;
      await host(
        tester,
        AppErrorState(screen: 'learn/continue', onRetry: () => retried++),
      );
      expect(find.text('We couldn’t load this'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('state-retry')));
      expect(retried, 1);
      await tester.tap(find.byKey(const ValueKey('state-report')));
      await tester.pumpAndSettle();
      expect(find.text('What went wrong?'), findsOneWidget);
    });

    testWidgets('offline banner says how old the copy is and retries', (
      tester,
    ) async {
      var retried = 0;
      await host(
        tester,
        AppOfflineBanner(
          savedAt: DateTime(2026, 12, 6, 7),
          now: DateTime(2026, 12, 6, 9),
          onRetry: () => retried++,
        ),
      );
      expect(find.textContaining('Last updated: 2 h ago'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('jcf-offline-retry')));
      expect(retried, 1);
    });

    testWidgets('not available offline opens the downloads', (tester) async {
      await host(
        tester,
        const NotAvailableOfflineState(itemTitle: 'A More Conscious Tomorrow'),
      );
      expect(
        find.textContaining('A More Conscious Tomorrow isn’t saved'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('state-open-downloads')));
      await tester.pumpAndSettle();
      expect(find.text('stub /lessons/downloads'), findsOneWidget);
    });
  });

  group('22.5–22.8 access', () {
    const secret = Text('secret lesson');

    testWidgets('a guest is invited to sign in', (tester) async {
      await host(
        tester,
        const TierGate(tier: AccessTier.member, child: secret),
      );
      expect(find.text('secret lesson'), findsNothing);
      expect(find.text('For JCF members'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('gate-sign-in')));
      await tester.pumpAndSettle();
      expect(find.text('stub /login'), findsOneWidget);
    });

    testWidgets('a member gets member content', (tester) async {
      await host(
        tester,
        const TierGate(tier: AccessTier.member, child: secret),
        signedIn: true,
      );
      expect(find.text('secret lesson'), findsOneWidget);
    });

    testWidgets('a member is never asked to sign in for student content', (
      tester,
    ) async {
      await host(
        tester,
        const TierGate(
          tier: AccessTier.student,
          programName: 'InnerSpace',
          child: secret,
        ),
        signedIn: true,
      );
      expect(find.text('secret lesson'), findsNothing);
      expect(find.byKey(const ValueKey('gate-sign-in')), findsNothing);
      expect(find.text('Part of the student path'), findsOneWidget);
      expect(find.textContaining('InnerSpace programme'), findsOneWidget);
    });

    testWidgets('a student gets student content', (tester) async {
      await host(
        tester,
        const TierGate(tier: AccessTier.student, child: secret),
        signedIn: true,
        student: true,
      );
      expect(find.text('secret lesson'), findsOneWidget);
    });

    testWidgets('access denied points to the centre', (tester) async {
      await host(tester, const AccessDeniedState());
      expect(find.text('This isn’t open to your account'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('state-contact-centre')));
      await tester.pumpAndSettle();
      expect(find.text('stub /centres'), findsOneWidget);
    });
  });

  group('22.9–22.13 payments and permissions', () {
    testWidgets('payment pending keeps the reference and amount', (
      tester,
    ) async {
      var checks = 0;
      await host(
        tester,
        PaymentPendingState(
          reference: 'JCF-2026-00142',
          amount: 'GHS 1,450.00',
          onCheck: () => checks++,
        ),
      );
      expect(find.text('JCF-2026-00142'), findsOneWidget);
      expect(find.text('GHS 1,450.00'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('state-pay-check')));
      expect(checks, 1);
    });

    testWidgets('verification lists its steps', (tester) async {
      phone(tester);
      await tester.pumpWidget(
        settingsApp(
          '/test',
          home: const TransactionVerificationState(
            steps: [
              ('Payment received by Paystack', JcfStepState.done),
              ('Matching it to your registration', JcfStepState.active),
              ('Reserving your room', JcfStepState.waiting),
            ],
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Confirming your payment'), findsOneWidget);
      expect(find.text('Reserving your room'), findsOneWidget);
    });

    testWidgets('camera blocked opens the phone settings', (tester) async {
      var photos = 0;
      phone(tester);
      await tester.pumpWidget(
        settingsApp(
          '/test',
          home: CameraBlockedState(onUsePhotos: () => photos++),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Camera access is off'), findsOneWidget);
      expect(find.text('2. Turn on Camera'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('jcf-permission-allow')));
      expect(settingsOpener.opened, 1);
      await tester.tap(find.byKey(const ValueKey('jcf-permission-alt')));
      expect(photos, 1);
    });

    testWidgets('QR and media primers explain before asking', (tester) async {
      var allowed = 0, typed = 0;
      phone(tester);
      await tester.pumpWidget(
        settingsApp(
          '/test',
          home: QrScannerPermissionState(
            onAllow: () => allowed++,
            onEnterCode: () => typed++,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Scan a QR code'), findsOneWidget);
      await tester.tap(find.text('Allow camera'));
      await tester.tap(find.text('Enter the code instead'));
      expect((allowed, typed), (1, 1));

      await tester.pumpWidget(
        settingsApp(
          '/test',
          home: MediaPermissionState(onAllow: () => allowed++),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Save to your photos?'), findsOneWidget);
      await tester.tap(find.text('Allow and save'));
      expect(allowed, 2);
    });
  });

  group('22.15–22.17 share, confirm, success', () {
    testWidgets('share sheet: WhatsApp, copy link, more options', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(
        settingsApp(
          '/test',
          home: Consumer(
            builder: (context, ref, _) => TextButton(
              onPressed: () => showAppShareSheet(
                context,
                ref,
                title: 'Freedom begins within',
                url: 'https://jcf.example/i/1',
              ),
              child: const Text('share'),
            ),
          ),
        ),
      );
      for (final (key, expected) in [
        (
          'share-whatsapp',
          'whatsapp:Freedom begins within\nhttps://jcf.example/i/1',
        ),
        ('share-copy', 'copy:https://jcf.example/i/1'),
        (
          'jcf-share-more',
          'system:Freedom begins within\nhttps://jcf.example/i/1',
        ),
      ]) {
        await tester.tap(find.text('share'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(ValueKey(key)));
        await tester.pumpAndSettle();
        expect(share.calls.last, expected);
      }
    });

    testWidgets('confirmation puts the safe choice first', (tester) async {
      bool? result;
      phone(tester);
      await tester.pumpWidget(
        settingsApp(
          '/test',
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async => result = await confirmAction(
                context,
                title: 'Cancel your place?',
                body: 'Your place will be released.',
                confirmLabel: 'Cancel my place',
                cancelLabel: 'Keep my place',
              ),
              child: const Text('go'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('Keep my place')).dy,
        lessThan(tester.getTopLeft(find.text('Cancel my place')).dy),
      );
      await tester.tap(find.text('Cancel my place'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });

    testWidgets('success says what happened and what is next', (tester) async {
      var next = 0;
      await host(
        tester,
        AppSuccessState(
          title: 'You’re registered',
          details: const [('Reference', 'JCF-2026-00142')],
          actionLabel: 'View my QR ticket',
          onAction: () => next++,
        ),
      );
      await tester.tap(find.text('View my QR ticket'));
      expect(next, 1);
    });
  });

  group('22.18 help', () {
    testWidgets('lists every way to get help', (tester) async {
      phone(tester);
      await open(tester, '/settings/help');
      for (final key in [
        'help-faq',
        'help-centre',
        'help-contact',
        'help-report',
        'help-my-reports',
        'help-terms',
      ]) {
        expect(find.byKey(ValueKey(key)), findsOneWidget, reason: key);
      }
    });

    testWidgets('search opens the FAQ with the words', (tester) async {
      phone(tester);
      await open(tester, '/settings/help');
      await tester.enterText(
        find.byKey(const ValueKey('help-search')).last,
        'payment',
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text('Is my payment safe?'), findsOneWidget);
      expect(find.text('Why can’t I create an account?'), findsNothing);
    });
  });

  group('22.19 FAQ', () {
    testWidgets('lists, filters by category and opens an answer', (
      tester,
    ) async {
      phone(tester);
      await open(tester, '/settings/help/faq');
      expect(find.text('Why can’t I create an account?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('faq-cat-payments')));
      await tester.pumpAndSettle();
      expect(find.text('Why can’t I create an account?'), findsNothing);
      await tester.tap(find.text('Is my payment safe?'));
      await tester.pumpAndSettle();
      expect(find.text('Payments are handled by Paystack.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('faq-yes-f2')));
      await tester.pumpAndSettle();
      expect(supportRepo.votes, [('f2', true)]);
      expect(find.text('Thanks for telling us.'), findsOneWidget);
    });

    testWidgets('searching for nothing offers to report it', (tester) async {
      phone(tester);
      await open(tester, '/settings/help/faq');
      await tester.enterText(
        find.byKey(const ValueKey('faq-search')).last,
        'zzz',
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text('Nothing matches that'), findsOneWidget);
      expect(supportRepo.faqQueries.last, ('zzz', null));
    });

    testWidgets('English fallback is said plainly', (tester) async {
      phone(tester);
      supportRepo.faqFallback = true;
      await open(tester, '/settings/help/faq');
      expect(find.textContaining('Showing English'), findsOneWidget);
    });
  });

  group('22.20 report a problem', () {
    Future<void> fill(WidgetTester tester) async {
      await tester.tap(find.byKey(const ValueKey('rp-cat-broken')));
      await tester.enterText(
        find.byKey(const ValueKey('rp-details')).last,
        'The lesson video stops at 12 minutes.',
      );
      await tester.pumpAndSettle();
    }

    testWidgets('asks for a category and details first', (tester) async {
      phone(tester);
      await open(tester, '/settings/help/report');
      await tester.tap(find.byKey(const ValueKey('rp-send')));
      await tester.pumpAndSettle();
      expect(find.text('Choose what went wrong.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('rp-cat-payment')));
      await tester.tap(find.byKey(const ValueKey('rp-send')));
      await tester.pumpAndSettle();
      expect(find.text('Tell us a little about what happened.'), findsOne);
      expect(supportRepo.reports, isEmpty);
    });

    testWidgets('sends with context and no screenshot by default', (
      tester,
    ) async {
      phone(tester);
      await open(tester, '/settings/help/report?screen=learn/continue');
      await fill(tester);
      await tester.tap(find.byKey(const ValueKey('rp-send')));
      await tester.pumpAndSettle();
      final sent = supportRepo.reports.single;
      expect(sent.category, ProblemCategory.broken);
      expect(sent.screenshot, isNull);
      expect(sent.context!.screen, 'learn/continue');
      expect(sent.context!.platform, 'ios');
      expect(screenshots.asked, 0);
      expect(find.text('JCF-PR-000001'), findsOneWidget);
    });

    testWidgets('a picked screenshot goes; context stays off when switched', (
      tester,
    ) async {
      phone(tester);
      await open(tester, '/settings/help/report');
      await fill(tester);
      await tester.tap(find.byKey(const ValueKey('rp-attach')));
      await tester.pumpAndSettle();
      expect(screenshots.asked, 1);
      await tester.ensureVisible(find.byKey(const ValueKey('rp-context')));
      await tester.tap(find.byKey(const ValueKey('rp-context')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('rp-send')));
      await tester.pumpAndSettle();
      final sent = supportRepo.reports.single;
      expect(sent.screenshot, isNotNull);
      expect(sent.context, isNull);
    });

    testWidgets('a removed screenshot is not sent', (tester) async {
      phone(tester);
      await open(tester, '/settings/help/report');
      await fill(tester);
      await tester.tap(find.byKey(const ValueKey('rp-attach')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('rp-remove-shot')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('rp-send')));
      await tester.pumpAndSettle();
      expect(supportRepo.reports.single.screenshot, isNull);
    });

    testWidgets('says when screenshots can’t be received', (tester) async {
      phone(tester);
      supportRepo.reportRejects = 'screenshots_off';
      await open(tester, '/settings/help/report');
      await fill(tester);
      await tester.tap(find.byKey(const ValueKey('rp-send')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('rp-error')), findsOneWidget);
      expect(find.textContaining('can’t be received yet'), findsOneWidget);
    });

    testWidgets('a screen name that isn’t a plain path is dropped', (
      tester,
    ) async {
      phone(tester);
      await open(
        tester,
        '/settings/help/report?screen=${Uri.encodeComponent('https://evil')}',
      );
      await fill(tester);
      await tester.tap(find.byKey(const ValueKey('rp-send')));
      await tester.pumpAndSettle();
      expect(supportRepo.reports.single.context!.screen, '');
    });

    test('the report route carries the screen', () {
      expect(reportProblemRoute(), '/settings/help/report');
      expect(
        reportProblemRoute(screen: 'learn/continue'),
        '/settings/help/report?screen=learn%2Fcontinue',
      );
    });

    testWidgets('your reports show the office’s reply', (tester) async {
      phone(tester);
      supportRepo.mine = [
        ProblemReport(
          id: 'p3',
          reference: 'JCF-PR-000003',
          category: 'content',
          details: 'Audio cuts out',
          status: 'resolved',
          createdAt: DateTime(2026, 12, 1),
          reply: 'Fixed in the new upload.',
        ),
      ];
      await open(tester, '/settings/help/reports');
      expect(find.text('Fixed in the new upload.'), findsOneWidget);
      expect(find.text('Resolved'), findsOneWidget);
    });
  });

  group('layout', () {
    for (final path in [
      '/settings/help',
      '/settings/help/faq',
      '/settings/help/report',
      '/settings/help/reports',
    ]) {
      testWidgets('no overflow at 320×568, text ×1.6: $path', (tester) async {
        phone(tester, width: 320, height: 568);
        await open(tester, path, textScale: 1.6);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('gates and errors fit at 320×568, text ×1.6', (tester) async {
      phone(tester, width: 320, height: 568);
      await tester.pumpWidget(
        settingsApp(
          '/test',
          textScale: 1.6,
          home: const SingleChildScrollView(
            child: Column(
              children: [
                TierGate(tier: AccessTier.member, child: SizedBox()),
                AppErrorState(),
                NotAvailableOfflineState(),
                AccessDeniedState(),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
