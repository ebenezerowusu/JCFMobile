import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jcf_mobile/features/practice/practice_reminders.dart';
import 'package:jcf_mobile/features/settings/about_screens.dart';
import 'package:jcf_mobile/features/support/support_models.dart';

import 'support/settings_fakes.dart';

/// Settings (design 21.1–21.16).

void phone(WidgetTester tester, {double width = 390, double height = 900}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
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

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  await tester.scrollUntilVisible(
    f,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetSettings);

  group('21.1 settings home', () {
    testWidgets('links to every sub-screen', (tester) async {
      phone(tester);
      final links = {
        'st-app-language': 'stub /settings/language',
        'st-content-languages': 'stub /lessons/languages',
        'st-notifications': 'stub /notifications/preferences',
        'st-reminders': 'stub /practice/reminders',
        'st-quality': 'stub /lessons/downloads/manage',
        'st-offline': 'stub /lessons/downloads/manage',
        'st-storage': 'stub /lessons/downloads',
        'st-privacy': 'What others see',
        'st-terms': 'stub /legal/terms',
        'st-privacy-policy': 'stub /legal/privacy',
        'st-about': 'Our centres',
        'st-support': 'Talk to us',
        'st-help': 'Frequently asked questions',
        'st-version': 'Copy details for support',
      };
      for (final MapEntry(key: key, value: expected) in links.entries) {
        await open(tester, '/settings');
        await tapKey(tester, key);
        expect(find.text(expected), findsWidgets, reason: key);
      }
    });

    testWidgets('shows each current value on the right', (tester) async {
      phone(tester);
      stReminders = const [
        PracticeReminder(slot: 0),
        PracticeReminder(slot: 1, hour: 20),
        PracticeReminder(slot: 2, enabled: false),
      ];
      stDownloads = [aDownload('a'), aDownload('b')];
      await open(tester, '/settings');
      expect(find.text('English, Twi'), findsOneWidget);
      expect(find.text('2 on'), findsOneWidget);
      expect(find.text('Wi-Fi only'), findsOneWidget);
      expect(find.text('200 MB'), findsOneWidget);
    });

    testWidgets('a guest has no sign out row', (tester) async {
      phone(tester);
      await open(tester, '/settings', signedIn: false);
      expect(find.byKey(const ValueKey('st-sign-out')), findsNothing);
    });

    testWidgets('sign out opens the sign-out sheet', (tester) async {
      phone(tester);
      await open(tester, '/settings');
      await tapKey(tester, 'st-sign-out');
      expect(find.text('Sign out?'), findsOneWidget);
    });

    testWidgets('a guest’s notifications row opens the permission screen', (
      tester,
    ) async {
      phone(tester);
      await open(tester, '/settings', signedIn: false);
      await tapKey(tester, 'st-notifications');
      expect(find.text('stub /settings/notifications'), findsOneWidget);
    });
  });

  group('21.9 data and privacy', () {
    testWidgets('what others see switches save at once', (tester) async {
      phone(tester);
      await open(tester, '/settings/privacy');
      await tester.tap(find.text('Show my name in group lists'));
      await tester.pumpAndSettle();
      expect(stProfile.prefCalls.last, {'groups': false, 'testimonies': null});
      await tester.tap(find.text('Show my name on testimonies'));
      await tester.pumpAndSettle();
      expect(stProfile.prefCalls.last, {'groups': null, 'testimonies': true});
    });

    testWidgets('a switch that fails to save goes back and says so', (
      tester,
    ) async {
      phone(tester);
      stProfile.failPrefs = true;
      await open(tester, '/settings/privacy');
      await tester.tap(find.text('Show my name in group lists'));
      await tester.pumpAndSettle();
      expect(find.textContaining('didn’t save'), findsOneWidget);
    });

    testWidgets('usage and crash switches stay on the phone', (tester) async {
      phone(tester);
      await open(tester, '/settings/privacy');
      expect(find.textContaining('doesn’t collect usage'), findsOneWidget);
      await tester.tap(find.text('Usage statistics'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Crash reports'));
      await tester.pumpAndSettle();
      expect(improveStore.saved.usageStats, isFalse);
      expect(improveStore.saved.crashReports, isFalse);
      expect(improveStore.writes, 2);
    });

    testWidgets('get a copy of my data asks first, then shows it pending', (
      tester,
    ) async {
      phone(tester);
      await open(tester, '/settings/privacy');
      await tapKey(tester, 'st-export');
      expect(find.text('Ask for a copy of your data?'), findsOneWidget);
      await tester.tap(find.text('Ask for my data'));
      await tester.pumpAndSettle();
      expect(supportRepo.exports, 1);
      expect(find.textContaining('we’ll email it by'), findsOneWidget);
    });

    testWidgets('delete my account: 30 days, records kept, confirmed', (
      tester,
    ) async {
      phone(tester);
      await open(tester, '/settings/privacy');
      await tapKey(tester, 'st-delete-account');
      expect(find.textContaining('within 30 days'), findsWidgets);
      expect(
        find.text('Gift and order records are kept as the law requires.'),
        findsOneWidget,
      );
      // Nothing is sent until the person says they understand.
      final submit = find.byKey(const ValueKey('st-delete-account-submit'));
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('Delete your account?'), findsNothing);

      await tester.enterText(
        find.byKey(const ValueKey('st-delete-reason')).last,
        'Moving abroad',
      );
      await tester.tap(find.byKey(const ValueKey('st-delete-understood')));
      await tester.pumpAndSettle();
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('Delete your account?'), findsOneWidget);
      // The safe choice cancels.
      await tester.tap(find.text('Keep my account'));
      await tester.pumpAndSettle();
      expect(supportRepo.deletions, isEmpty);

      await tester.tap(submit);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete my account').last);
      await tester.pumpAndSettle();
      expect(supportRepo.deletions, ['Moving abroad']);
      expect(find.text('Request sent'), findsOneWidget);
    });

    testWidgets('a waiting deletion can be cancelled', (tester) async {
      phone(tester);
      supportRepo.status = PrivacyStatus(
        accountDeletion: PrivacyRequest(
          id: 'd2',
          status: 'pending',
          dueBy: DateTime(2027, 1, 5),
        ),
      );
      await open(tester, '/settings/privacy');
      expect(find.text('Account deletion requested'), findsOneWidget);
      await tapKey(tester, 'st-delete-account');
      await tester.tap(find.text('Cancel the request'));
      await tester.pumpAndSettle();
      expect(supportRepo.cancels, 1);
      expect(find.text('Delete my account'), findsOneWidget);
    });

    testWidgets('a guest is asked to sign in for data requests', (
      tester,
    ) async {
      phone(tester);
      await open(tester, '/settings/privacy', signedIn: false);
      expect(find.byKey(const ValueKey('st-export')), findsNothing);
      expect(find.text('What others see'), findsNothing);
      expect(find.byKey(const ValueKey('st-privacy-sign-in')), findsOneWidget);
      expect(find.text('Usage statistics'), findsOneWidget);
    });
  });

  group('21.12–21.14 about, contact, version', () {
    testWidgets('about shows the numbers and opens the website', (
      tester,
    ) async {
      phone(tester);
      await open(tester, '/settings/about');
      expect(find.text('1,550'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      await tapKey(tester, 'st-website');
      expect(launcher.calls, ['link:https://www.jancosmicfoundation.org']);
    });

    testWidgets('contact lists channels, hours and ask a teacher', (
      tester,
    ) async {
      phone(tester);
      await open(tester, '/settings/support');
      expect(find.textContaining('Monday – Friday'), findsOneWidget);
      await tapKey(tester, 'st-whatsapp');
      expect(launcher.calls.last, 'link:https://wa.me/233300000100');
      await tapKey(tester, 'st-email');
      expect(launcher.calls.last, 'email:support@jcf.example');
      await tapKey(tester, 'st-call');
      expect(launcher.calls.last, 'call:+233 30 000 0100');
      await tapKey(tester, 'st-ask-teacher');
      expect(find.text('stub /guidance'), findsOneWidget);
    });

    testWidgets('contact says so when it can’t load, and retries', (
      tester,
    ) async {
      phone(tester);
      supportRepo.infoFails = true;
      await open(tester, '/settings/support');
      expect(find.text('We couldn’t load this'), findsOneWidget);
      supportRepo.infoFails = false;
      await tester.tap(find.byKey(const ValueKey('state-retry')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('st-whatsapp')), findsOneWidget);
    });

    test('support details carry no personal data', () {
      final text = supportDetailsText(
        version: '1.0.0',
        build: '42',
        device: const DeviceDetails(system: 'ios', systemVersion: '18.1'),
        language: 'fr',
      );
      expect(text, contains('1.0.0 (42)'));
      expect(text, contains('ios 18.1'));
      expect(text, contains('Language: fr'));
      for (final personal in ['Ama', 'Owusu', '@', '+233']) {
        expect(text, isNot(contains(personal)));
      }
    });

    testWidgets('copy details puts only those on the clipboard', (
      tester,
    ) async {
      phone(tester);
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await open(tester, '/settings/version');
      await tapKey(tester, 'st-copy-details');
      expect(copied, contains('ios 18.1'));
      expect(copied, isNot(contains('ama.owusu@example.com')));
      expect(find.text('Details copied'), findsOneWidget);
    });

    testWidgets('licences open the licence page', (tester) async {
      phone(tester);
      await open(tester, '/settings/version');
      await tapKey(tester, 'st-licences');
      expect(find.byType(LicensePage), findsOneWidget);
    });
  });

  group('21.15 delete downloaded content', () {
    testWidgets('keeps the current level’s lessons when asked', (tester) async {
      phone(tester);
      stLevelCourse = 'level-2';
      stDownloads = [
        aDownload('a'),
        aDownload('l1', course: 'level-2'),
        aDownload('l2', course: 'level-2'),
      ];
      await open(tester, '/settings');
      await tapKey(tester, 'st-delete-downloads');
      expect(find.text('Delete all downloads?'), findsOneWidget);
      expect(find.text('3 items · 300 MB will be freed.'), findsOneWidget);
      expect(
        find.text('Your progress, notes and certificates stay.'),
        findsOneWidget,
      );
      expect(find.text('Delete 1 item · 100 MB'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('st-delete-confirm')));
      await tester.pumpAndSettle();
      expect(fakeDownloads.deleteAllCalls, ['level-2']);
      expect(find.text('Downloads deleted'), findsOneWidget);
    });

    testWidgets('deletes everything with the option off', (tester) async {
      phone(tester);
      stLevelCourse = 'level-2';
      stDownloads = [aDownload('a'), aDownload('l1', course: 'level-2')];
      await open(tester, '/settings');
      await tapKey(tester, 'st-delete-downloads');
      await tester.tap(find.text('Keep my current level’s lessons'));
      await tester.pumpAndSettle();
      expect(find.text('Delete 2 items · 200 MB'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('st-delete-confirm')));
      await tester.pumpAndSettle();
      expect(fakeDownloads.deleteAllCalls, [null]);
    });

    testWidgets('without a current level there is no keep option', (
      tester,
    ) async {
      phone(tester);
      stDownloads = [aDownload('a')];
      await open(tester, '/settings');
      await tapKey(tester, 'st-delete-downloads');
      expect(find.byKey(const ValueKey('st-keep-level')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('st-delete-cancel')));
      await tester.pumpAndSettle();
      expect(fakeDownloads.deleteAllCalls, isEmpty);
    });
  });

  group('21.16 sign out', () {
    testWidgets('says exactly what is cleared', (tester) async {
      phone(tester);
      stDownloads = [aDownload('a'), aDownload('b')];
      await open(tester, '/settings');
      await tapKey(tester, 'st-sign-out');
      expect(find.textContaining('including 2 downloads (200 MB)'), findsOne);
      expect(
        find.text('Practice reminders on this phone are turned off.'),
        findsOneWidget,
      );
      expect(find.text('Stay Signed In'), findsOneWidget);
    });
  });

  group('layout', () {
    for (final path in [
      '/settings',
      '/settings/privacy',
      '/settings/privacy/delete-account',
      '/settings/about',
      '/settings/support',
      '/settings/version',
    ]) {
      testWidgets('no overflow at 320×568, text ×1.6: $path', (tester) async {
        phone(tester, width: 320, height: 568);
        stDownloads = [aDownload('a')];
        await open(tester, path, textScale: 1.6);
        expect(tester.takeException(), isNull);
        await tester.drag(
          find.byType(Scrollable).first,
          const Offset(0, -2000),
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
