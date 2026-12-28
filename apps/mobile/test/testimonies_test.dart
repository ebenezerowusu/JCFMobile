import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jcf_mobile/features/testimonies/testimony_api.dart';
import 'package:jcf_mobile/features/testimonies/testimony_models.dart';
import 'package:jcf_mobile/features/testimonies/testimony_widgets.dart';

import 'support/community_fakes.dart';

/// Testimonies (design 17): reading (guests too), anonymity, writing with
/// a draft, name and website consent, status, the editor's suggestion and
/// withdrawing.
void main() {
  setUp(() {
    resetCommunity();
    tmRepo.published['1'] = testimony(healthNote: true);
    tmRepo.published['2'] = testimony(
      id: 2,
      title: 'Farm days taught me patience',
      theme: TestimonyTheme.practice,
      author: 'Kwame O.',
      centre: 'Accra Centre',
    );
    tmRepo.published['3'] = testimony(
      id: 3,
      title: 'They sat with me',
      theme: TestimonyTheme.gratitude,
      author: null,
      centre: 'Tema Centre',
      nameDisplay: NameDisplay.anonymous,
    );
    tmRepo.mineById['10'] = testimony(
      id: 10,
      title: 'Patience came back to our home',
      body: 'My husband and I argued most evenings. Original words.',
      theme: TestimonyTheme.family,
      author: 'Ama O.',
      centre: 'Accra Centre',
      status: TestimonyStatus.changesSuggested,
      suggested: 'A shorter version from the editor.',
      editorNote: 'We shortened the middle.',
    );
    tmRepo.mineById['11'] = testimony(
      id: 11,
      title: 'My first silent retreat',
      status: TestimonyStatus.submitted,
    );
    tmRepo.mineById['12'] = testimony(
      id: 12,
      title: 'Morning sittings changed my mornings',
      author: 'Ama O.',
      centre: 'Accra Centre',
      website: true,
    );
    tmRepo.mineById['13'] = testimony(
      id: 13,
      title: 'A story naming others',
      status: TestimonyStatus.declined,
      declineReason: 'It names another person.',
    );
  });

  group('models', () {
    test('an anonymous testimony never carries a name', () {
      final x = testimonyFromJiva({
        'id': '019b-1',
        'title': 'T',
        'body': 'B',
        'author_name': 'Ama Owusu',
        'anonymous': true,
      });
      expect(x.anonymous, isTrue);
      expect(x.authorName, isNull);
    });

    test('draft is ready only with a title, enough words and a theme', () {
      const d = TestimonyDraft(title: 'T', body: 'Too short');
      expect(d.ready, isFalse);
      expect(
        d.copyWith(body: 'x' * 30, theme: TestimonyTheme.peace).ready,
        isTrue,
      );
      expect(
        d.copyWith(body: 'x' * 2001, theme: TestimonyTheme.peace).ready,
        isFalse,
      );
    });

    test('short names and initials', () {
      expect(shortName('Ama Owusu'), 'Ama O.');
      expect(shortName('Ama'), 'Ama');
      expect(initialsOf('Abena Kyei'), 'AK');
    });
  });

  group('17.1 feed · 17.2 detail — guests may read', () {
    testWidgets('a guest reads the feed and a testimony', (tester) async {
      await openAt(tester, '/testimonies', loggedIn: false);
      expect(find.text('I stopped waking at 3 AM'), findsOneWidget);
      expect(find.text('Abena K.'), findsOneWidget);
      expect(find.byKey(const ValueKey('tm-mine-link')), findsNothing);
      await seeIt(tester, find.text('A member'));
      expect(find.text('A member'), findsOneWidget);
      await seeIt(tester, find.text('I stopped waking at 3 AM'));
      await tester.tap(find.text('I stopped waking at 3 AM'));
      await tester.pumpAndSettle();
      expect(
        find.text('After the April retreat I kept up the evening sitting.'),
        findsOneWidget,
      );
      expect(
        find.text('A personal experience, not medical advice.'),
        findsOneWidget,
      );
      expect(find.textContaining('Kumasi Centre · shared'), findsOneWidget);
    });

    testWidgets('anonymity is respected in the feed and detail', (
      tester,
    ) async {
      await openAt(tester, '/testimonies/3', loggedIn: false);
      expect(find.text('A member'), findsOneWidget);
      expect(find.textContaining('Tema Centre'), findsOneWidget);
    });

    testWidgets('theme chips filter', (tester) async {
      await openAt(tester, '/testimonies');
      await tapIt(tester, 'theme-practice');
      expect(find.text('Farm days taught me patience'), findsOneWidget);
      expect(find.text('I stopped waking at 3 AM'), findsNothing);
    });

    testWidgets('a guest asked to share is sent to sign in', (tester) async {
      await openAt(tester, '/testimonies', loggedIn: false);
      await tapIt(tester, 'tm-share');
      expect(find.text('Sign in to share a testimony'), findsOneWidget);
      expect(tmRepo.submitted, isEmpty);
    });

    for (final path in ['/testimonies/mine', '/testimonies/mine/10']) {
      testWidgets('a guest cannot open $path', (tester) async {
        await openAt(tester, path, loggedIn: false);
        expect(find.text('Sign in to share a testimony'), findsOneWidget);
      });
    }

    testWidgets('a missing testimony says so', (tester) async {
      await openAt(tester, '/testimonies/999');
      expect(
        find.text('This testimony is no longer available.'),
        findsOneWidget,
      );
    });
  });

  group('17.3 submit · 17.4 review · 17.5 sent', () {
    testWidgets('writes, chooses name and website, sends with consent', (
      tester,
    ) async {
      await openAt(tester, '/testimonies/new');
      expect(find.text('Share a testimony'), findsOneWidget);
      expect(
        find.text(
          'Photos can’t be added in the app yet. Your words are what matter.',
        ),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const ValueKey('tm-title')).first,
        'Patience came back to our home',
      );
      await tester.enterText(
        find.byKey(const ValueKey('tm-body')).first,
        'My husband and I argued most evenings. Now we sit together.',
      );
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();
      expect(find.text('Draft saved'), findsOneWidget);
      expect(tmDrafts.saved!.title, 'Patience came back to our home');
      await tapIt(tester, 'tm-theme-family');
      await tapIt(tester, 'tm-continue');
      // 17.4
      expect(find.text('Before you send'), findsOneWidget);
      expect(find.text('Ama O. · Accra Centre'), findsOneWidget);
      expect(find.text('Ama Owusu'), findsOneWidget);
      expect(find.text('A member'), findsOneWidget);
      expect(find.textContaining('By sending, you agree'), findsOneWidget);
      await tapIt(tester, 'tm-name-anonymous');
      await tapIt(tester, 'tm-website');
      await tapIt(tester, 'tm-send');
      final sent = tmRepo.submitted.single;
      expect(sent.nameDisplay, NameDisplay.anonymous);
      expect(sent.websiteConsent, isTrue);
      expect(sent.theme, TestimonyTheme.family);
      expect(tmDrafts.saved, isNull);
      // 17.5
      expect(find.text('Thank you for sharing'), findsOneWidget);
      await tapIt(tester, 'tm-sent-mine');
      expect(find.text('My testimonies'), findsOneWidget);
    });

    testWidgets('continue waits for enough words and a theme', (tester) async {
      await openAt(tester, '/testimonies/new');
      await tester.enterText(find.byKey(const ValueKey('tm-title')).first, 'T');
      await tester.enterText(
        find.byKey(const ValueKey('tm-body')).first,
        'Short',
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Write a little more, at least a sentence or two.'),
        findsOneWidget,
      );
      await tapIt(tester, 'tm-continue');
      expect(find.text('Before you send'), findsNothing);
    });

    testWidgets('a saved draft comes back', (tester) async {
      tmDrafts.saved = const TestimonyDraft(
        title: 'Saved title',
        body: 'Saved body with enough words in it.',
        theme: TestimonyTheme.peace,
      );
      await openAt(tester, '/testimonies/new');
      expect(find.text('Saved title'), findsOneWidget);
      await tapIt(tester, 'tm-continue');
      expect(find.text('Before you send'), findsOneWidget);
      await tapIt(tester, 'tm-edit');
      expect(find.text('Share a testimony'), findsOneWidget);
    });
  });

  group('17.6 my testimonies · 17.7 status', () {
    testWidgets('each status says what is happening', (tester) async {
      phoneSize(tester, height: 1400);
      await tester.pumpWidget(communityApp('/testimonies/mine'));
      await tester.pumpAndSettle();
      expect(find.text('Your answer needed'), findsOneWidget);
      expect(
        find.text('The editor suggested a shorter version.'),
        findsOneWidget,
      );
      expect(find.text('Waiting for review'), findsOneWidget);
      expect(
        find.text('An editor will read it within a week.'),
        findsOneWidget,
      );
      expect(find.text('Published'), findsOneWidget);
      expect(
        find.text(
          'In the app and on the website · shown as Ama O. · Accra Centre',
        ),
        findsOneWidget,
      );
      expect(find.text('Not published'), findsOneWidget);
      expect(find.text('It names another person.'), findsOneWidget);
    });

    testWidgets('the writer sees the suggestion and approves it', (
      tester,
    ) async {
      await openAt(tester, '/testimonies/mine/10');
      expect(
        find.text('From the editor: “We shortened the middle.”'),
        findsOneWidget,
      );
      expect(find.text('A shorter version from the editor.'), findsOneWidget);
      await tester.tap(find.text('What you wrote'));
      await tester.pumpAndSettle();
      expect(
        find.text('My husband and I argued most evenings. Original words.'),
        findsOneWidget,
      );
      await tapIt(tester, 'tm-approve');
      expect(tmRepo.approved, ['10']);
      expect(find.text('Published. Thank you for sharing.'), findsOneWidget);
    });

    testWidgets('keep my version', (tester) async {
      await openAt(tester, '/testimonies/mine/10');
      await tapIt(tester, 'tm-keep');
      expect(tmRepo.kept, ['10']);
      expect(find.text('Being reviewed'), findsOneWidget);
    });

    testWidgets('withdraws after publishing, after asking', (tester) async {
      await openAt(tester, '/testimonies/mine/12');
      await tapIt(tester, 'tm-withdraw');
      expect(find.text('Withdraw this testimony?'), findsOneWidget);
      await tapIt(tester, 'tm-withdraw-confirm');
      expect(tmRepo.withdrawn, ['12']);
      expect(find.text('Withdrawn'), findsOneWidget);
    });

    testWidgets('a declined testimony shows the reason and cannot withdraw', (
      tester,
    ) async {
      await openAt(tester, '/testimonies/mine/13');
      expect(find.text('The editor said'), findsOneWidget);
      expect(find.byKey(const ValueKey('tm-withdraw')), findsNothing);
    });
  });

  group('layout', () {
    for (final location in [
      '/testimonies',
      '/testimonies/1',
      '/testimonies/3',
      '/testimonies/new',
      '/testimonies/sent',
      '/testimonies/mine',
      '/testimonies/mine/10',
      '/testimonies/mine/13',
    ]) {
      for (final rtl in [false, true]) {
        testWidgets(
          'no overflow at 320×568, text ×1.6${rtl ? ', RTL' : ''}: $location',
          (tester) async {
            phoneSize(tester, width: 320, height: 568);
            await tester.pumpWidget(
              communityApp(
                location,
                textScale: 1.6,
                direction: rtl ? TextDirection.rtl : TextDirection.ltr,
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          },
        );
      }
    }

    testWidgets('the review step fits at 320×568, text ×1.6', (tester) async {
      tmDrafts.saved = const TestimonyDraft(
        title: 'Saved title',
        body: 'Saved body with enough words in it.',
        theme: TestimonyTheme.peace,
      );
      phoneSize(tester, width: 320, height: 568);
      await tester.pumpWidget(communityApp('/testimonies/new', textScale: 1.6));
      await tester.pumpAndSettle();
      await tapIt(tester, 'tm-continue');
      expect(find.text('Before you send'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
