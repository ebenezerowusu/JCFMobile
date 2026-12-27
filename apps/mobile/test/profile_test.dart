import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:jcf_mobile/features/downloads/download_models.dart';
import 'package:jcf_mobile/features/profile/profile_models.dart';

import 'support/profile_fakes.dart';

/// Profile & membership (design 20): the profile, edits as change requests
/// (before → after, undo, note, withdraw, declined reasons), office-only
/// fields, the sign-in email change by code, the photo sheet, the offline
/// card, the QR and its full screen, and My activity.
void main() {
  setUp(resetProfile);

  group('models', () {
    test('the draft keeps only real changes', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final draft = container.read(profileDraftProvider.notifier);
      draft.set('profession', '  Head   teacher ', 'Teacher');
      expect(container.read(profileDraftProvider).changes, {
        'profession': 'Head teacher',
      });
      draft.set('profession', 'Teacher', 'Teacher');
      expect(container.read(profileDraftProvider).isEmpty, isTrue);
      draft.setVerifiedEmail('New@Example.com', 'tok', 'old@example.com');
      expect(
        container.read(profileDraftProvider).changes['email'],
        'new@example.com',
      );
      expect(container.read(profileDraftProvider).emailToken, 'tok');
      draft.undo('email');
      expect(container.read(profileDraftProvider).emailToken, isNull);
      draft.set('centre', '2', '1', label: 'Tema Centre');
      expect(
        container.read(profileDraftProvider).labels['centre'],
        'Tema Centre',
      );
      expect(container.read(profileDraftProvider).fields, ['centre']);
    });

    test('profile JSON never carries office-only fields', () {
      final p = ProfileData.fromJson({
        'id': 1,
        'full_name': 'Ama Owusu',
        'religion': 'X',
        'father_name': 'Y',
        'pending_fields': ['profession'],
        'centre': {'id': 2, 'name': 'Tema Centre'},
      });
      expect(p.valueOf('religion'), '');
      expect(p.valueOf('father_name'), '');
      expect(p.pendingFields, {'profession'});
      expect(p.centreName, 'Tema Centre');
      expect(p.valueOf('centre'), '2');
    });

    test('initials', () {
      expect(profileInitials('Ama Owusu'), 'AO');
      expect(profileInitials('Ama'), 'A');
      expect(profileInitials('  '), '');
    });

    test('only known screens open from an activity entry', () {
      expect(safeActivityRoute('/give/mine/gifts/4'), '/give/mine/gifts/4');
      expect(safeActivityRoute('/shop/orders/JCF-SHOP-2026-0042'), isNotNull);
      expect(safeActivityRoute('/practice/morning-meditation'), isNotNull);
      for (final bad in [
        'https://evil.example',
        '/admin',
        '/give/mine/gifts/x',
        '/lessons/../x',
        '',
      ]) {
        expect(safeActivityRoute(bad), isNull, reason: bad);
      }
    });

    test('the card survives the cache round trip without its link', () {
      final card = aCard().withPhoto(null);
      final back = MembershipCard.fromJson(card.toCacheJson());
      expect(back.membershipNumber, 'JCF-M-01482');
      expect(back.qr, card.qr);
      expect(back.active, isTrue);
      expect(back.photoUrl, isNull);
    });
  });

  group('20.1 My profile', () {
    testWidgets('header, badges, centre, card row and menu', (tester) async {
      await openProfile(tester, '/profile');
      expect(find.text('Ama Owusu'), findsOneWidget);
      expect(find.text('Member'), findsOneWidget);
      expect(find.text('Student · Level 2'), findsOneWidget);
      expect(find.text('Accra Centre'), findsWidgets);
      expect(find.text('JCF-M-01482 · works offline'), findsOneWidget);
      expect(find.text('Personal information'), findsOneWidget);
      expect(
        find.text('ama.owusu@example.com · +233200000182'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('pf-pending-note')), findsNothing);
    });

    testWidgets('a waiting change is said, and opens Profile changes', (
      tester,
    ) async {
      pfRepo.profileData = aProfile(pending: {'profession'}, pendingCount: 1);
      await openProfile(tester, '/profile');
      expect(
        find.text('1 change is waiting for the office. Tap to see it.'),
        findsOneWidget,
      );
      await tapKey(tester, 'pf-pending-note');
      expect(find.text('Profile changes'), findsOneWidget);
    });

    testWidgets('a guest is asked to sign in', (tester) async {
      await openProfile(tester, '/profile', loggedIn: false);
      expect(find.text('Sign in to see your profile'), findsOneWidget);
    });

    testWidgets('the card row opens the card', (tester) async {
      await openProfile(tester, '/profile');
      await tapKey(tester, 'pf-card-row');
      expect(find.text('Show my QR code'), findsOneWidget);
    });
  });

  group('20.2 personal information · 20.6 review', () {
    testWidgets('an edit shows before and after, with undo', (tester) async {
      await openProfile(tester, '/profile/personal');
      await seeIt(tester, find.byKey(const ValueKey('pf-office-only')));
      expect(find.byKey(const ValueKey('pf-office-only')), findsOneWidget);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 2000));
      await tester.pumpAndSettle();
      for (final field in officeOnlyFields) {
        expect(find.byKey(ValueKey('pf-field-$field')), findsNothing);
      }
      await tester.enterText(
        find.byKey(const ValueKey('pf-field-profession')).first,
        'Head teacher',
      );
      await tester.pumpAndSettle();
      expect(find.text('Review 1 change'), findsOneWidget);
      await tapKey(tester, 'pf-review');
      expect(find.text('Teacher'), findsOneWidget);
      expect(find.text('Head teacher'), findsOneWidget);
      await tapKey(tester, 'pf-undo-profession');
      expect(find.text('Nothing to send yet'), findsOneWidget);
    });

    testWidgets('typing the old value back removes the change', (tester) async {
      await openProfile(tester, '/profile/personal');
      final field = find.byKey(const ValueKey('pf-field-profession')).first;
      await tester.enterText(field, 'Head teacher');
      await tester.pumpAndSettle();
      await tester.enterText(field, 'Teacher');
      await tester.pumpAndSettle();
      expect(find.text('Review changes'), findsOneWidget);
    });

    testWidgets('sending carries the changes and the note', (tester) async {
      await openProfile(tester, '/profile/personal');
      await tester.enterText(
        find.byKey(const ValueKey('pf-field-profession')).first,
        'Head teacher',
      );
      await tester.enterText(
        find.byKey(const ValueKey('pf-field-residence')).first,
        'East Legon, Accra',
      );
      await tester.pumpAndSettle();
      await tapKey(tester, 'pf-review');
      await tester.enterText(
        find.byKey(const ValueKey('pf-note')).first,
        'Promoted and moved house.',
      );
      await tester.pumpAndSettle();
      expect(find.text('Send 2 changes'), findsOneWidget);
      await tapKey(tester, 'pf-send');
      expect(pfRepo.submitted.single.changes, {
        'profession': 'Head teacher',
        'residence': 'East Legon, Accra',
      });
      expect(pfRepo.submitted.single.note, 'Promoted and moved house.');
      // Lands on Profile changes, waiting.
      expect(find.text('Profile changes'), findsOneWidget);
      expect(find.text('Teacher → Head teacher'), findsOneWidget);
      expect(find.text('Waiting'), findsNWidgets(2));
    });

    testWidgets('a field waiting for the office cannot be edited', (
      tester,
    ) async {
      pfRepo.profileData = aProfile(pending: {'profession'}, pendingCount: 1);
      await openProfile(tester, '/profile/personal');
      expect(
        find.text('Waiting for the office to check a change'),
        findsWidgets,
      );
    });

    testWidgets('gender uses the segmented choice', (tester) async {
      await openProfile(tester, '/profile/personal');
      await tester.tap(find.text('Male'));
      await tester.pumpAndSettle();
      await tapKey(tester, 'pf-review');
      expect(find.text('Female'), findsOneWidget);
      expect(find.text('Male'), findsOneWidget);
    });
  });

  group('20.3 photo sheet', () {
    testWidgets('choosing a photo adds it to the changes and sends it', (
      tester,
    ) async {
      await openProfile(tester, '/profile');
      await tapKey(tester, 'pf-avatar');
      expect(find.textContaining('the office checks it first'), findsOneWidget);
      await tapKey(tester, 'pf-photo-gallery');
      expect(picker.asked, [PhotoSource.gallery]);
      await tester.tap(find.text('Review changes'));
      await tester.pumpAndSettle();
      expect(find.text('Initials only'), findsOneWidget);
      expect(find.text('New photo'), findsOneWidget);
      await tapKey(tester, 'pf-send');
      expect(pfRepo.submitted.single.photo, isNotNull);
    });

    testWidgets('taking a photo uses the camera; nothing picked adds nothing', (
      tester,
    ) async {
      picker.next = null;
      await openProfile(tester, '/profile');
      await tapKey(tester, 'pf-avatar');
      await tapKey(tester, 'pf-photo-camera');
      expect(picker.asked, [PhotoSource.camera]);
      await tapKey(tester, 'pf-edit');
      expect(find.text('Review changes'), findsOneWidget);
    });

    testWidgets('without the private photo store, no picking is offered', (
      tester,
    ) async {
      pfRepo.profileData = aProfile(photosEnabled: false);
      await openProfile(tester, '/profile');
      await tapKey(tester, 'pf-avatar');
      expect(find.textContaining('aren’t open yet'), findsOneWidget);
      expect(find.byKey(const ValueKey('pf-photo-gallery')), findsNothing);
      expect(find.byKey(const ValueKey('pf-photo-camera')), findsNothing);
    });

    testWidgets('removing an approved photo is immediate, after a check', (
      tester,
    ) async {
      pfRepo.profileData = aProfile(photoUrl: 'https://x/photo');
      await openProfile(tester, '/profile');
      await tapKey(tester, 'pf-avatar');
      await tapKey(tester, 'pf-photo-remove');
      await tapKey(tester, 'pf-photo-remove-confirm');
      expect(pfRepo.photoRemovals, 1);
      expect(find.text('Photo removed'), findsOneWidget);
    });
  });

  group('20.4 contact information', () {
    testWidgets('email is the sign-in detail; the phone is a contact detail', (
      tester,
    ) async {
      pfRepo.emailChangeOn = true;
      await openProfile(tester, '/profile/contact');
      expect(find.textContaining('you sign in with this'), findsOneWidget);
      expect(find.text('Verified'), findsOneWidget);
      expect(
        find.textContaining('send a code to the new email'),
        findsOneWidget,
      );
      expect(
        find.textContaining('You sign in with your email'),
        findsOneWidget,
      );
    });

    testWidgets('until JIVA takes them, no email change or second phone', (
      tester,
    ) async {
      await openProfile(tester, '/profile/contact');
      expect(find.byKey(const ValueKey('pf-email-change')), findsNothing);
      expect(find.byKey(const ValueKey('pf-field-telephone')), findsNothing);
      expect(find.byKey(const ValueKey('pf-field-phone')), findsOneWidget);
      pfRepo
        ..emailChangeOn = true
        ..secondPhoneOn = true;
      await openProfile(tester, '/profile/contact');
      expect(find.byKey(const ValueKey('pf-email-change')), findsOneWidget);
      expect(find.byKey(const ValueKey('pf-field-telephone')), findsOneWidget);
    });

    testWidgets('a new email needs its code, then joins the changes', (
      tester,
    ) async {
      pfRepo.emailChangeOn = true;
      await openProfile(tester, '/profile/contact');
      await tapKey(tester, 'pf-email-change');
      await tester.enterText(
        find.byKey(const ValueKey('pf-email-input')).first,
        'New@Example.com',
      );
      await tapKey(tester, 'pf-email-send');
      expect(pfRepo.codeRequests, ['new@example.com']);
      expect(find.textContaining('n•••@example.com'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('pf-email-code')).first,
        '000000',
      );
      await tapKey(tester, 'pf-email-confirm');
      expect(
        find.text('That code isn’t right or has expired.'),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const ValueKey('pf-email-code')).first,
        '123456',
      );
      await tapKey(tester, 'pf-email-confirm');
      expect(find.byKey(const ValueKey('pf-email-new')), findsOneWidget);
      await tapKey(tester, 'pf-review');
      expect(find.text('new@example.com'), findsOneWidget);
      await tapKey(tester, 'pf-send');
      expect(pfRepo.submitted.single.changes['email'], 'new@example.com');
      expect(pfRepo.submitted.single.emailToken, 'token-for-new@example.com');
    });

    testWidgets('an email already in use is explained', (tester) async {
      await openProfile(tester, '/profile/contact/email');
      await tester.enterText(
        find.byKey(const ValueKey('pf-email-input')).first,
        'taken@example.com',
      );
      await tapKey(tester, 'pf-email-send');
      expect(find.textContaining('already on another record'), findsOneWidget);
    });

    testWidgets('the leader switch changes at once', (tester) async {
      await openProfile(tester, '/profile/contact');
      await tapKey(tester, 'pf-leader-switch');
      expect(pfRepo.leaderSwitches, [false]);
      expect(pfRepo.submitted, isEmpty);
    });

    testWidgets('undoing the email drops its code proof', (tester) async {
      await openProfile(tester, '/profile/contact/email');
      await tester.enterText(
        find.byKey(const ValueKey('pf-email-input')).first,
        'new@example.com',
      );
      await tapKey(tester, 'pf-email-send');
      await tester.enterText(
        find.byKey(const ValueKey('pf-email-code')).first,
        '123456',
      );
      await tapKey(tester, 'pf-email-confirm');
      await tester.pumpWidget(profileApp('/profile/contact'));
      await tester.pumpAndSettle();
      await tapKey(tester, 'pf-review');
      await tapKey(tester, 'pf-undo-email');
      expect(find.text('Nothing to send yet'), findsOneWidget);
    });
  });

  group('20.5 preferred centre', () {
    testWidgets('choosing a centre becomes a before → after change', (
      tester,
    ) async {
      await openProfile(tester, '/profile/centre');
      expect(find.text('Current'), findsOneWidget);
      await tapKey(tester, 'pf-centre-2');
      await tapKey(tester, 'pf-review');
      expect(find.text('Accra Centre'), findsOneWidget);
      expect(find.text('Tema Centre'), findsOneWidget);
      await tapKey(tester, 'pf-send');
      expect(pfRepo.submitted.single.changes['centre'], '2');
    });

    testWidgets('search narrows the list; "no centre yet" stays', (
      tester,
    ) async {
      await openProfile(tester, '/profile/centre');
      await tester.enterText(
        find.byKey(const ValueKey('pf-centre-search')).first,
        'kum',
      );
      await tester.pumpAndSettle();
      expect(find.text('Kumasi Centre'), findsOneWidget);
      expect(find.text('Tema Centre'), findsNothing);
      expect(find.text('No centre yet'), findsOneWidget);
    });
  });

  group('20.7 changes awaiting approval', () {
    ChangeRequest request({
      String id = '5',
      RequestStatus status = RequestStatus.pending,
      List<ChangeItem>? changes,
    }) => ChangeRequest(
      id: id,
      status: status,
      createdAt: profileNow,
      changes:
          changes ??
          const [
            ChangeItem(
              field: 'profession',
              before: 'Teacher',
              after: 'Head teacher',
            ),
            ChangeItem(
              field: 'residence',
              before: 'Madina',
              after: 'East Legon',
            ),
            ChangeItem(
              field: 'photo',
              after: 'photo',
              status: ChangeStatus.declined,
              reason: 'The face is hard to see. Please try a brighter photo.',
            ),
          ],
    );

    testWidgets('status per change, the declined reason and a new photo', (
      tester,
    ) async {
      pfRepo.requests = [request()];
      await openProfile(tester, '/profile/changes');
      expect(
        find.textContaining('usually checked within 2 working days'),
        findsOneWidget,
      );
      expect(find.text('Waiting'), findsNWidgets(2));
      expect(find.text('Not approved'), findsOneWidget);
      expect(
        find.textContaining('The face is hard to see.', findRichText: true),
        findsOneWidget,
      );
      await tapKey(tester, 'pf-new-photo');
      expect(find.text('Profile photo'), findsWidgets);
    });

    testWidgets('withdraw asks first, then withdraws', (tester) async {
      pfRepo.requests = [request()];
      await openProfile(tester, '/profile/changes');
      await tapKey(tester, 'pf-withdraw-5');
      expect(find.text('Withdraw this request?'), findsOneWidget);
      await tapKey(tester, 'pf-withdraw-confirm');
      expect(pfRepo.withdrawn, ['5']);
      expect(find.text('Withdrawn'), findsNWidgets(2));
      expect(find.byKey(const ValueKey('pf-withdraw-5')), findsNothing);
    });

    testWidgets('a reviewed request has no withdraw', (tester) async {
      pfRepo.requests = [
        request(
          status: RequestStatus.partlyApproved,
          changes: const [
            ChangeItem(
              field: 'profession',
              before: 'Teacher',
              after: 'Head teacher',
              status: ChangeStatus.approved,
            ),
            ChangeItem(
              field: 'hometown',
              before: 'Akropong',
              after: 'Aburi',
              status: ChangeStatus.declined,
              reason: 'Please give the full name.',
            ),
          ],
        ),
      ];
      await openProfile(tester, '/profile/changes');
      expect(find.text('Approved'), findsOneWidget);
      expect(
        find.textContaining('Hometown not approved:', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining('Please give the full name.', findRichText: true),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('pf-withdraw-5')), findsNothing);
    });

    testWidgets('empty', (tester) async {
      await openProfile(tester, '/profile/changes');
      expect(find.text('No changes sent'), findsOneWidget);
    });
  });

  group('20.8 status', () {
    testWidgets('member and student cards, set by the office', (tester) async {
      await openProfile(tester, '/profile/status');
      expect(find.byKey(const ValueKey('pf-status-member')), findsOneWidget);
      expect(
        find.text('Accra Centre · on record since March 2019'),
        findsOneWidget,
      );
      expect(find.text('Members-only teachings and replays'), findsOneWidget);
      expect(
        find.text('Awareness & Balance · 7 of 12 lessons'),
        findsOneWidget,
      );
      expect(find.text('Level 2 lessons and practices'), findsOneWidget);
      await tapKey(tester, 'pf-contact-centre');
      expect(find.text('stub /centres/1'), findsOneWidget);
    });

    testWidgets('a member who is not a student sees only the member card', (
      tester,
    ) async {
      pfRepo.profileData = aProfile(isStudent: false);
      await openProfile(tester, '/profile/status');
      expect(find.byKey(const ValueKey('pf-status-student')), findsNothing);
    });
  });

  group('20.9–20.11 the card', () {
    testWidgets('online: shown and saved on the phone', (tester) async {
      await openProfile(tester, '/profile/card');
      expect(find.byKey(const ValueKey('pf-card-number')), findsOneWidget);
      expect(find.text('Saved on this phone'), findsOneWidget);
      expect(find.byKey(const ValueKey('pf-card-offline')), findsNothing);
      expect(cardCache.writes, 1);
      expect(cardCache.saved!.qr, contains('SIGNED'));
    });

    testWidgets('offline: the saved card opens with a note', (tester) async {
      pfRepo.cardFails = true;
      cardCache.saved = aCard();
      await openProfile(tester, '/profile/card');
      expect(find.byKey(const ValueKey('pf-card-offline')), findsOneWidget);
      expect(find.text('JCF-M-01482'), findsOneWidget);
      expect(find.text('Show my QR code'), findsOneWidget);
    });

    testWidgets('offline with nothing saved: an error with retry', (
      tester,
    ) async {
      pfRepo.cardFails = true;
      await openProfile(tester, '/profile/card');
      expect(find.text('Couldn’t load this'), findsOneWidget);
    });

    testWidgets('an inactive card has no QR', (tester) async {
      pfRepo.cardData = aCard(active: false, qr: '');
      await openProfile(tester, '/profile/card');
      expect(find.byKey(const ValueKey('pf-show-qr')), findsNothing);
      expect(find.textContaining('isn’t active'), findsOneWidget);
    });

    testWidgets('the QR carries the signed code only', (tester) async {
      await openProfile(tester, '/profile/card/qr');
      final qr = tester.widget<QrImageView>(find.byType(QrImageView));
      expect(qr, isNotNull);
      expect(
        find.bySemanticsLabel('Membership QR code for Ama Owusu'),
        findsOneWidget,
      );
      expect(find.text('Checking in at your centre'), findsOneWidget);
    });

    testWidgets('get a new code asks, then reissues', (tester) async {
      await openProfile(tester, '/profile/card/qr');
      await tapKey(tester, 'pf-new-code');
      await tapKey(tester, 'pf-new-code-confirm');
      expect(pfRepo.reissues, 1);
      expect(
        find.text('New code ready. The old one no longer works.'),
        findsOneWidget,
      );
    });

    testWidgets('full screen raises brightness and restores it on close', (
      tester,
    ) async {
      await openProfile(tester, '/profile/card/qr');
      await tapKey(tester, 'pf-full-screen');
      expect(brightness.raised, 1);
      expect(find.text('Brightness raised'), findsOneWidget);
      expect(
        find.text('Works offline · hold steady for the scanner'),
        findsOneWidget,
      );
      expect(find.text('JCF-M-01482 · Accra Centre'), findsOneWidget);
      await tapKey(tester, 'pf-full-close');
      expect(brightness.restored, 1);
    });
  });

  group('20.12–20.13 my activity', () {
    void seed() {
      final gift = anItem(
        'giving',
        4,
        ActivityKind.giving,
        DateTime(2026, 12, 3, 8),
        title: 'Aburi Retreat House',
        amount: '200.00',
        route: '/give/mine/gifts/4',
      );
      final practice = anItem(
        'practice',
        9,
        ActivityKind.practice,
        DateTime(2026, 12, 3, 6, 10),
        title: 'Morning meditation',
        minutes: 20,
        hideable: true,
        route: '/practice/morning-meditation',
        note: 'Calmer than yesterday.',
        week: 4,
        streak: 6,
      );
      final reg = anItem(
        'registration',
        2,
        ActivityKind.registration,
        DateTime(2026, 11, 28, 10),
        title: 'Harmattan Silent Retreat',
      );
      pfRepo.activityByKind[null] = [gift, practice, reg];
      pfRepo.activityByKind[ActivityKind.giving] = [gift];
      pfRepo.details['giving:4'] = gift;
      pfRepo.details['practice:9'] = practice;
    }

    testWidgets('grouped by day, with downloads from the phone', (
      tester,
    ) async {
      seed();
      downloads = [
        DownloadRecord(
          key: 'teaching:1',
          kind: 'teaching',
          objectId: 1,
          title: 'Sunday Satsang',
          url: 'u',
          filename: 'f',
          downloadedAt: DateTime(2026, 12, 2, 18),
          totalBytes: 48000000,
          status: DownloadStatus.done,
        ),
      ];
      await openProfile(tester, '/profile/activity');
      expect(find.text('TODAY · THU, DEC 3'), findsOneWidget);
      expect(find.text('YESTERDAY'), findsOneWidget);
      expect(find.text('Gift to Aburi Retreat House'), findsOneWidget);
      expect(find.text('Downloaded Sunday Satsang'), findsOneWidget);
      await seeIt(tester, find.text('Registered for Harmattan Silent Retreat'));
      expect(
        find.text('Registered for Harmattan Silent Retreat'),
        findsOneWidget,
      );
    });

    testWidgets('filters by kind', (tester) async {
      seed();
      await openProfile(tester, '/profile/activity');
      await tapKey(tester, 'pf-kind-giving');
      expect(find.text('Gift to Aburi Retreat House'), findsOneWidget);
      expect(find.text('Morning meditation'), findsNothing);
    });

    testWidgets('a practice entry: details, open, and remove with undo', (
      tester,
    ) async {
      seed();
      await openProfile(tester, '/profile/activity');
      await tester.tap(find.text('Morning meditation'));
      await tester.pumpAndSettle();
      expect(find.text('20 minutes'), findsWidgets);
      expect(find.text('4 sessions'), findsOneWidget);
      expect(find.text('6 days'), findsOneWidget);
      expect(find.textContaining('Calmer than yesterday.'), findsOneWidget);
      await tapKey(tester, 'pf-hide');
      await tapKey(tester, 'pf-hide-confirm');
      expect(pfRepo.hidden, ['practice:9']);
      expect(find.text('Removed from your activity'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(pfRepo.unhidden, ['practice:9']);
    });

    testWidgets('a gift cannot be removed, and opens its record', (
      tester,
    ) async {
      seed();
      await openProfile(tester, '/profile/activity');
      await tester.tap(find.text('Gift to Aburi Retreat House'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('pf-hide')), findsNothing);
      expect(find.text('GHS 200'), findsOneWidget);
      await tapKey(tester, 'pf-open-original');
      expect(find.text('stub /give/mine/gifts/4'), findsOneWidget);
    });

    testWidgets('empty', (tester) async {
      await openProfile(tester, '/profile/activity');
      expect(find.text('Nothing here yet'), findsOneWidget);
    });

    testWidgets('a guest is asked to sign in', (tester) async {
      await openProfile(tester, '/profile/activity', loggedIn: false);
      expect(find.text('Sign in to see your profile'), findsOneWidget);
    });
  });

  group('accessibility', () {
    for (final path in [
      '/profile',
      '/profile/personal',
      '/profile/contact',
      '/profile/centre',
      '/profile/status',
      '/profile/card',
      '/profile/card/qr',
      '/profile/card/full',
      '/profile/activity',
    ]) {
      testWidgets('no overflow at 320×568 with large text: $path', (
        tester,
      ) async {
        pfRepo.activityByKind[null] = [
          anItem(
            'giving',
            4,
            ActivityKind.giving,
            DateTime(2026, 12, 3, 8),
            title: 'Aburi Retreat House with a long name',
            amount: '200.00',
          ),
        ];
        phoneSize(tester, width: 320, height: 568);
        await tester.pumpWidget(profileApp(path, textScale: 1.6));
        await tester.pumpAndSettle();
        await expectNoOverflow(tester);
      });
    }

    testWidgets('no overflow on review and changes, right to left', (
      tester,
    ) async {
      pfRepo.requests = [
        ChangeRequest(
          id: '5',
          status: RequestStatus.pending,
          createdAt: profileNow,
          changes: const [
            ChangeItem(
              field: 'residence',
              before: 'Madina, Accra',
              after: 'East Legon, Accra',
            ),
          ],
        ),
      ];
      phoneSize(tester, width: 320, height: 568);
      await tester.pumpWidget(
        profileApp(
          '/profile/changes',
          textScale: 1.6,
          direction: TextDirection.rtl,
        ),
      );
      await tester.pumpAndSettle();
      await expectNoOverflow(tester);
    });

    testWidgets('targets are at least 48 pixels', (tester) async {
      await openProfile(tester, '/profile');
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    });
  });
}
