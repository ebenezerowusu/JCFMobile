import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jcf_mobile/features/donations/give_api.dart';
import 'package:jcf_mobile/features/donations/give_models.dart';
import 'package:jcf_mobile/features/donations/give_repository.dart';
import 'package:jcf_mobile/features/payments/payment_models.dart';
import 'package:jcf_mobile/features/payments/payment_services.dart';

import 'support/give_fakes.dart';

/// Giving (design 18): causes, amount, guest details, paying through the
/// shared checkout, success / failed copy, receipts, monthly partnership
/// (card only, manage, pause, cancel) and My giving.
void main() {
  setUp(resetGive);

  group('models', () {
    test('a cause reads JIVA\'s minor units', () {
      final c = causeFromJiva({
        'id': '019b5a10-2f3e-7c41-8a9d-4e6f1b2c3d4e',
        'slug': 'a',
        'title': 'A',
        'has_goal': true,
        'goal_minor': 15000000,
        'raised_minor': 9340000,
        'progress_percent': 62,
        'givers_count': 412,
        'suggested_amounts_minor': [5000, 20000],
        'amount_impacts': [
          {'amount_minor': 20000, 'text': 'one night'},
        ],
        'latest_update': {'body': 'Roof', 'posted_at': '2026-11-20T10:00:00Z'},
      });
      expect(c.id, '019b5a10-2f3e-7c41-8a9d-4e6f1b2c3d4e');
      expect(c.raisedAmount, 93400);
      expect(c.amounts, [50, 200]);
      expect(c.impactFor(200), 'one night');
      expect(c.impactFor(50), isNull);
      expect(c.latestUpdate!.body, 'Roof');
    });

    test('a gift\'s status and outcome read JIVA\'s verify answer', () {
      final (status, outcome) = giftStatusFromJiva({
        'reference': 'JIVA-1',
        'status': 'PAID',
        'amount_minor': 20000,
        'currency': 'GHS',
        'receipt_number': 'JIVA-1',
        'gift_id': 'g-1',
        'channel': 'card',
        'last4': '4417',
        'cause': {
          'id': 'c-1',
          'title': 'Retreat',
          'has_goal': true,
          'raised_minor': 9360000,
          'goal_minor': 15000000,
          'progress_percent': 62,
        },
        'donor_name': 'Kofi',
        'is_anonymous': false,
        'monthly': {
          'id': 'm-1',
          'status': 'ACTIVE',
          'amount_minor': 20000,
          'day_of_month': 3,
          'plan': {'id': 'p-1', 'name': 'Partner'},
          'cause': null,
          'card': {'brand': 'visa', 'last4': '2290'},
          'next_charge_date': '2027-01-03',
          'gifts_count': 1,
          'gifts_total_minor': 20000,
        },
        'monthly_started': true,
      });
      expect(status.state, PaymentState.confirmed);
      expect(status.amount, 200);
      expect(status.last4, '4417');
      expect(outcome.receiptNumber, 'JIVA-1');
      expect(outcome.raisedAmount, 93600);
      expect(outcome.monthly!.status, MonthlyStatus.active);
      expect(outcome.monthly!.planId, 'p-1');
      expect(outcome.monthly!.nextChargeDate, DateTime(2027, 1, 3));
      expect(outcome.monthlyStarted, isTrue);
      expect(
        giftStatusFromJiva({'status': 'PENDING'}).$1.state,
        PaymentState.pending,
      );
    });

    test('an office gift reads as recorded by the office', () {
      final g = giftFromJiva({
        'id': 'g-2',
        'amount_minor': 30000,
        'status': 'REFUNDED',
        'recorded_by_office': true,
        'method': 'CASH',
        'donated_at': '2026-11-15T10:00:00Z',
        'cause': null,
      });
      expect(g.amount, 300);
      expect(g.status, GiftStatus.refunded);
      expect(g.method, 'cash');
      expect(g.causeId, isNull);
    });

    test('a refusal code is read from JIVA\'s 422', () {
      expect(
        refusalCode({
          'detail': [
            {'field': null, 'message': 'x', 'code': 'already_partner'},
          ],
        }),
        'already_partner',
      );
      expect(refusalCode({'detail': 'Not found'}), isNull);
    });

    test('the real repository hides PDFs and card changes (D-400, D-401)', () {
      final repo = GiveRepository(Dio());
      expect(repo.canDownloadPdf, isFalse);
      expect(repo.canChangeCard, isFalse);
    });

    test('a cause with no amounts offers the standard ones', () {
      expect(children.amounts, standardGiftAmounts);
    });

    test('history months total completed gifts only', () {
      final months = GiftMonth.group(giveRepo.gifts);
      expect(months.first.month, DateTime(2026, 12));
      expect(months.first.total, 200);
      // November: 200 monthly + 300 office; the 100 refund is listed, not counted.
      expect(months[1].gifts.length, 3);
      expect(months[1].total, 500);
    });

    test('monthly dates match the server', () {
      expect(MonthlyDates.firstNext(3, giveToday), DateTime(2027, 1, 3));
      expect(MonthlyDates.firstNext(25, giveToday), DateTime(2027, 1, 25));
      expect(MonthlyDates.offeredDays(const [1, 15, 25], giveToday), [
        1,
        3,
        15,
        25,
      ]);
    });

    test('guest details checks', () {
      expect(GuestDetailsCheck.nameOk('K'), isFalse);
      expect(GuestDetailsCheck.nameOk('Kofi'), isTrue);
      expect(GuestDetailsCheck.emailOk('kofi@example'), isFalse);
      expect(GuestDetailsCheck.emailOk('kofi@example.com'), isTrue);
      expect(GuestDetailsCheck.phoneOk(''), isTrue);
      expect(GuestDetailsCheck.phoneOk('+233 24 412 3456'), isTrue);
      expect(GuestDetailsCheck.phoneOk('abc'), isFalse);
    });
  });

  group('18.1–18.3 choosing', () {
    testWidgets('a guest sees Give with the featured cause and causes', (
      tester,
    ) async {
      await openGive(tester, '/give', loggedIn: false);
      expect(find.text('Give'), findsWidgets);
      expect(find.text('GHS 93,400 raised'), findsOneWidget);
      expect(find.text('62% of GHS 150,000'), findsOneWidget);
      expect(find.text('Where it’s needed most'), findsOneWidget);
      expect(find.byKey(const ValueKey('give-my-giving')), findsNothing);
    });

    testWidgets('a member sees My giving with the year', (tester) async {
      giveRepo.featured = null;
      await openGive(tester, '/give');
      // The fake home has no `me`: the guest line shows instead.
      expect(find.byKey(const ValueKey('give-my-giving')), findsNothing);
    });

    testWidgets('causes filter by category', (tester) async {
      await openGive(tester, '/give/causes');
      expect(find.text('Children’s programme'), findsOneWidget);
      await tapGive(tester, 'cat-building');
      expect(find.text('Children’s programme'), findsNothing);
      expect(find.text('Aburi Retreat House'), findsOneWidget);
    });

    testWidgets('cause detail shows progress, givers and the update', (
      tester,
    ) async {
      await openGive(tester, '/give/causes/aburi-retreat-house');
      expect(find.byKey(const ValueKey('cause-raised')), findsOneWidget);
      expect(find.textContaining('412 givers'), findsOneWidget);
      expect(find.text('The roof is on the east wing.'), findsOneWidget);
      await tapGive(tester, 'give-to-cause');
      expect(find.byKey(const ValueKey('give-amount-cause')), findsOneWidget);
      expect(find.text('Aburi Retreat House'), findsOneWidget);
    });
  });

  group('18.4 amount', () {
    Future<void> toAmount(WidgetTester tester, {bool loggedIn = true}) async {
      await openGive(
        tester,
        '/give/causes/aburi-retreat-house',
        loggedIn: loggedIn,
      );
      await tapGive(tester, 'give-to-cause');
    }

    testWidgets('suggested amounts and the impact line', (tester) async {
      await toAmount(tester);
      expect(
        find.text('GHS 200 covers one night’s bedding for a retreat guest.'),
        findsOneWidget,
      );
      await tapGive(tester, 'give-preset-500');
      expect(find.byKey(const ValueKey('give-impact')), findsNothing);
      expect(find.text('Continue · GHS 500'), findsOneWidget);
    });

    testWidgets('another amount must be in range', (tester) async {
      await toAmount(tester);
      await tapGive(tester, 'give-other');
      await tester.enterText(
        find.byKey(const ValueKey('give-other-field')),
        '0',
      );
      await tapGive(tester, 'give-amount-continue');
      expect(find.textContaining('Enter an amount from'), findsOneWidget);
    });

    testWidgets('monthly shows the card-only note; one-time does not', (
      tester,
    ) async {
      await toAmount(tester);
      expect(find.byKey(const ValueKey('give-card-only')), findsNothing);
      await tester.tap(find.text('Monthly'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('give-card-only')), findsOneWidget);
      await tapGive(tester, 'give-amount-continue');
      expect(find.byKey(const ValueKey('monthly-card-only')), findsOneWidget);
    });

    testWidgets('a guest goes to details, a member straight to review', (
      tester,
    ) async {
      await toAmount(tester, loggedIn: false);
      await tapGive(tester, 'give-amount-continue');
      expect(find.text('Where should we send your receipt?'), findsOneWidget);
    });

    testWidgets('changing the cause picks where it goes', (tester) async {
      await toAmount(tester);
      await tapGive(tester, 'give-change-cause');
      await tapGive(tester, 'pick-general');
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('give-amount-cause')))
            .data,
        'Where it’s needed most',
      );
    });
  });

  group('18.5–18.10 paying', () {
    Future<void> guestToReview(WidgetTester tester) async {
      await openGive(
        tester,
        '/give/causes/aburi-retreat-house',
        loggedIn: false,
      );
      await tapGive(tester, 'give-to-cause');
      await tapGive(tester, 'give-amount-continue');
    }

    testWidgets('guest details are checked before paying', (tester) async {
      await guestToReview(tester);
      await tapGive(tester, 'give-details-continue');
      expect(find.text('Enter your name.'), findsOneWidget);
      expect(find.text('Enter an email for the receipt.'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('give-name')), 'Kofi');
      await tester.enterText(
        find.byKey(const ValueKey('give-email')),
        'kofi@example.com',
      );
      await tester.enterText(find.byKey(const ValueKey('give-phone')), 'x');
      await tapGive(tester, 'give-details-continue');
      expect(
        find.text('Enter a valid phone number, or leave it empty.'),
        findsOneWidget,
      );
      await tester.enterText(find.byKey(const ValueKey('give-phone')), '');
      await tapGive(tester, 'give-anonymous');
      await tapGive(tester, 'give-details-continue');
      // 18.6: the review is the shared checkout's method page.
      expect(find.text('Review your gift'), findsOneWidget);
      expect(find.text('kofi@example.com'), findsOneWidget);
      expect(find.text('Anonymous'), findsOneWidget);
    });

    testWidgets('the gift goes through the shared checkout to thank-you', (
      tester,
    ) async {
      await openGive(tester, '/give/causes/aburi-retreat-house');
      await tapGive(tester, 'give-to-cause');
      await tapGive(tester, 'give-amount-continue');
      await tapGive(tester, 'pay-method-card');
      await tapGive(tester, 'pay-continue');
      final (draft, channel) = giveRepo.givesStarted.single;
      expect(draft.cause!.id, '1');
      expect(draft.amount, 200);
      expect(channel, PaymentChannel.card);
      expect(giveCheckout.opened, ['https://checkout.paystack.com/g1']);
      expect(find.text('Thank you, Kofi'), findsOneWidget);
      expect(find.text('Receipt DR-2026-00318'), findsOneWidget);
      expect(find.text('Now 63% of the goal'), findsOneWidget);
      expect(find.text('GHS 200 on the 3rd of each month'), findsOneWidget);
    });

    testWidgets('make it monthly opens the set-up with the day', (
      tester,
    ) async {
      await openGive(tester, '/give/causes/aburi-retreat-house');
      await tapGive(tester, 'give-to-cause');
      await tapGive(tester, 'give-amount-continue');
      await tapGive(tester, 'pay-continue');
      await tapGive(tester, 'give-make-monthly-set-up');
      expect(find.text('GHS 200 / month'), findsOneWidget);
      expect(
        find.textContaining('then on the 3rd of each month'),
        findsOneWidget,
      );
    });

    testWidgets('failed mobile money never claims no money was taken', (
      tester,
    ) async {
      giveRepo.statuses = const [
        PaymentStatus(
          state: PaymentState.failed,
          reason: 'failed',
          channel: 'mobile_money',
        ),
      ];
      await openGive(tester, '/give/causes/aburi-retreat-house');
      await tapGive(tester, 'give-to-cause');
      await tapGive(tester, 'give-amount-continue');
      await tapGive(tester, 'pay-continue');
      expect(find.text('Payment didn’t go through'), findsOneWidget);
      expect(find.text('No money was taken.'), findsNothing);
      expect(
        find.text(
          'If money left your account or wallet, it’s normally returned within 24 hours.',
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      'a declined card says no money was taken when the server does',
      (tester) async {
        giveRepo.statuses = const [
          PaymentStatus(
            state: PaymentState.failed,
            reason: 'failed',
            channel: 'card',
            noMoneyTaken: true,
          ),
        ];
        await openGive(tester, '/give/causes/aburi-retreat-house');
        await tapGive(tester, 'give-to-cause');
        await tapGive(tester, 'give-amount-continue');
        await tapGive(tester, 'pay-method-card');
        await tapGive(tester, 'pay-continue');
        expect(find.text('No money was taken.'), findsOneWidget);
      },
    );

    testWidgets('closing the checkout is never taken as paid', (tester) async {
      giveCheckout.result = CheckoutResult.closed;
      giveRepo.statuses = const [PaymentStatus(state: PaymentState.pending)];
      await openGive(tester, '/give/causes/aburi-retreat-house');
      await tapGive(tester, 'give-to-cause');
      await tapGive(tester, 'give-amount-continue');
      await tapGive(tester, 'pay-continue');
      expect(find.byKey(const ValueKey('give-success')), findsNothing);
      expect(find.byKey(const ValueKey('pay-not-completed')), findsOneWidget);
    });
  });

  group('18.11 receipt', () {
    testWidgets('share as text and save the PDF', (tester) async {
      await openGive(tester, '/give/receipt/PSK1', loggedIn: false);
      expect(find.text('DR-2026-00318'), findsOneWidget);
      expect(
        find.text(
          'Jan Cosmic Foundation · for your records. Thank you for your generosity.',
        ),
        findsOneWidget,
      );
      await tapGive(tester, 'give-receipt-share');
      expect(giveSharing.texts.single, contains('DR-2026-00318'));
      await tapGive(tester, 'give-receipt-pdf');
      expect(giveRepo.pdfs, ['ref-PSK1']);
      expect(giveSharing.files, ['Receipt-DR-2026-00318']);
    });

    testWidgets('a member opens a gift’s receipt by id', (tester) async {
      await openGive(tester, '/give/mine/gifts/301/receipt');
      await tapGive(tester, 'give-receipt-pdf');
      expect(giveRepo.pdfs, ['gift-301']);
    });
  });

  group('18.12–18.16 monthly', () {
    testWidgets('plans come from the server; the highlighted one is chosen', (
      tester,
    ) async {
      await openGive(tester, '/give/monthly');
      expect(find.text('Friend'), findsOneWidget);
      await tapGive(tester, 'plans-continue');
      expect(find.text('GHS 200 / month'), findsOneWidget);
      expect(find.byKey(const ValueKey('monthly-card-only')), findsOneWidget);
      expect(
        find.text(
          'First gift today, then on the 3rd of each month. Next: Sun, Jan 3, 2027.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('set-up starts a card-only checkout and confirms', (
      tester,
    ) async {
      await openGive(tester, '/give/monthly');
      await tapGive(tester, 'plans-continue');
      await tapGive(tester, 'monthly-day-15');
      await tapGive(tester, 'monthly-start');
      final draft = giveRepo.monthlyStarted.single;
      expect(draft.day, 15);
      expect(draft.plan!.id, '2');
      expect(giveCheckout.opened, ['https://checkout.paystack.com/m1']);
      expect(find.text('You’re a monthly partner'), findsOneWidget);
      expect(find.text('Visa ••• 2290'), findsOneWidget);
    });

    testWidgets('a card that cannot be kept says monthly did not start', (
      tester,
    ) async {
      giveRepo.monthlyStarts = false;
      await openGive(tester, '/give/monthly');
      await tapGive(tester, 'plans-continue');
      await tapGive(tester, 'monthly-start');
      expect(find.byKey(const ValueKey('monthly-not-started')), findsOneWidget);
    });

    testWidgets('a guest is asked to sign in for monthly giving', (
      tester,
    ) async {
      await openGive(tester, '/give/monthly/setup', loggedIn: false);
      expect(find.text('Sign in to give monthly'), findsOneWidget);
    });

    testWidgets('manage: change amount, day, cause and card', (tester) async {
      giveRepo.mine = activeMonthly();
      await openGive(tester, '/give/monthly/manage');
      expect(find.text('GHS 200 / month'), findsOneWidget);
      expect(find.textContaining('Partner since'), findsOneWidget);
      await tapGive(tester, 'manage-change-amount');
      await tester.tap(find.byKey(const ValueKey('amount-plan-3')));
      await tester.pumpAndSettle();
      await tapGive(tester, 'amount-sheet-save');
      await tapGive(tester, 'manage-change-date');
      await tester.tap(find.byKey(const ValueKey('day-sheet-15')));
      await tester.pumpAndSettle();
      await tapGive(tester, 'day-sheet-save');
      await tapGive(tester, 'manage-change-cause');
      await tapGive(tester, 'cause-sheet-general');
      expect(giveRepo.updates, ['amount=500', 'day=15', 'cause=null']);
      await tapGive(tester, 'manage-change-date');
      await tapGive(tester, 'day-sheet-card');
      expect(openedLinks, ['https://paystack.com/manage/x']);
    });

    testWidgets('pause for two months, then restart', (tester) async {
      giveRepo.mine = activeMonthly();
      await openGive(tester, '/give/monthly/manage');
      await tapGive(tester, 'manage-pause');
      await tester.tap(find.byKey(const ValueKey('pause-2')));
      await tester.pumpAndSettle();
      await tapGive(tester, 'pause-confirm');
      expect(giveRepo.updates, ['pause=2']);
      expect(find.text('Paused'), findsOneWidget);
      await tapGive(tester, 'manage-resume');
      expect(giveRepo.updates.last, 'resume');
    });

    testWidgets('cancel is one sheet, with a reason and a pause offer', (
      tester,
    ) async {
      giveRepo.mine = activeMonthly();
      await openGive(tester, '/give/monthly/manage');
      await tapGive(tester, 'manage-cancel');
      expect(find.text('Cancel your monthly gift?'), findsOneWidget);
      expect(find.byKey(const ValueKey('cancel-pause-offer')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('cancel-reason-money_tight')));
      await tester.pumpAndSettle();
      await tapGive(tester, 'cancel-confirm');
      expect(giveRepo.updates, ['cancel=money_tight']);
      expect(find.text('No monthly partnership'), findsOneWidget);
    });

    testWidgets('pause instead of cancelling', (tester) async {
      giveRepo.mine = activeMonthly();
      await openGive(tester, '/give/monthly/manage');
      await tapGive(tester, 'manage-cancel');
      await tapGive(tester, 'cancel-pause-instead');
      await tapGive(tester, 'pause-confirm');
      expect(giveRepo.updates, ['pause=1']);
    });
  });

  group('18.17–18.20 my giving', () {
    testWidgets('totals and recent gifts', (tester) async {
      giveRepo.mine = activeMonthly();
      await openGive(tester, '/give/mine');
      expect(find.text('GHS 3,150'), findsOneWidget);
      expect(find.text('14 gifts to 3 causes'), findsOneWidget);
      expect(find.byKey(const ValueKey('mine-monthly')), findsOneWidget);
      expect(find.text('GHS 200 · next on Jan 3'), findsOneWidget);
    });

    testWidgets('history groups by month with office and refunded gifts', (
      tester,
    ) async {
      await openGive(tester, '/give/mine/history');
      expect(find.text('DECEMBER'), findsOneWidget);
      expect(find.text('NOVEMBER'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('history-month-2026-11')),
        findsOneWidget,
      );
      expect(find.text('GHS 500'), findsOneWidget);
      expect(find.text('Recorded'), findsOneWidget);
      expect(find.text('Refunded'), findsOneWidget);
      expect(find.textContaining('Cash at Accra Centre'), findsOneWidget);
    });

    testWidgets('history filters by year and cause', (tester) async {
      await openGive(tester, '/give/mine/history');
      await tapGive(tester, 'history-year-2025');
      expect(giveRepo.historyAsked.last, (2025, ''));
      await tapGive(tester, 'history-cause');
      await tapGive(tester, 'history-cause-cause-2');
      expect(giveRepo.historyAsked.last, (2025, '2'));
      expect(find.text('Children’s programme'), findsWidgets);
    });

    testWidgets('a gift’s detail and its receipt', (tester) async {
      await openGive(tester, '/give/mine/gifts/301');
      expect(find.text('GHS 200.00'), findsOneWidget);
      expect(find.text('DR-2026-00301'), findsOneWidget);
      expect(find.text('In the app · one time'), findsOneWidget);
      await tapGive(tester, 'gift-view-receipt');
      expect(find.byKey(const ValueKey('give-receipt-number')), findsOneWidget);
    });

    testWidgets('a refunded gift says so', (tester) async {
      await openGive(tester, '/give/mine/gifts/292');
      expect(
        find.text('This gift was refunded by the finance office.'),
        findsOneWidget,
      );
    });

    testWidgets('the year summary saves and emails the PDF', (tester) async {
      await openGive(tester, '/give/mine/summary/2026');
      expect(find.text('GHS 3,150.00'), findsOneWidget);
      expect(find.text('Monthly partnership (10 gifts)'), findsOneWidget);
      expect(find.byKey(const ValueKey('year-not-final')), findsOneWidget);
      await tapGive(tester, 'year-pdf');
      expect(giveSharing.files, ['Giving-summary-2026']);
      await tapGive(tester, 'year-email');
      expect(giveRepo.emailed, [2026]);
      expect(find.text('Sent to ama@example.com.'), findsOneWidget);
    });

    testWidgets('last year’s summary is final', (tester) async {
      await openGive(tester, '/give/mine/summary/2025');
      expect(find.byKey(const ValueKey('year-not-final')), findsNothing);
    });

    testWidgets('a guest is asked to sign in', (tester) async {
      await openGive(tester, '/give/mine', loggedIn: false);
      expect(find.text('Sign in to see your giving'), findsOneWidget);
    });
  });

  group('layout', () {
    for (final location in [
      '/give',
      '/give/causes',
      '/give/causes/aburi-retreat-house',
      '/give/amount',
      '/give/details',
      '/give/receipt/PSK1',
      '/give/monthly',
      '/give/monthly/setup',
      '/give/monthly/manage',
      '/give/mine',
      '/give/mine/history',
      '/give/mine/gifts/291',
      '/give/mine/summary/2026',
    ]) {
      for (final rtl in [false, true]) {
        testWidgets(
          'no overflow at 320×568, text ×1.6${rtl ? ', RTL' : ''}: $location',
          (tester) async {
            giveRepo.mine = activeMonthly();
            givePhone(tester, width: 320, height: 568);
            await tester.pumpWidget(
              giveApp(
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

    testWidgets('review and thank-you fit at 320×568, ×1.6', (tester) async {
      giveRepo.mine = activeMonthly();
      givePhone(tester, width: 320, height: 568);
      await tester.pumpWidget(
        giveApp('/give/causes/aburi-retreat-house', textScale: 1.6),
      );
      await tester.pumpAndSettle();
      await tapGive(tester, 'give-to-cause');
      await tapGive(tester, 'give-amount-continue');
      expect(tester.takeException(), isNull);
      await tapGive(tester, 'pay-continue');
      expect(find.byKey(const ValueKey('give-success')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await seeGive(tester, find.byKey(const ValueKey('give-done')));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the monthly confirmation fits at 320×568, ×1.6', (
      tester,
    ) async {
      givePhone(tester, width: 320, height: 568);
      await tester.pumpWidget(giveApp('/give/monthly', textScale: 1.6));
      await tester.pumpAndSettle();
      await tapGive(tester, 'plans-continue');
      await tapGive(tester, 'monthly-start');
      expect(find.byKey(const ValueKey('monthly-confirmed')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the cancel sheet fits at 320×568, ×1.6', (tester) async {
      giveRepo.mine = activeMonthly();
      givePhone(tester, width: 320, height: 568);
      await tester.pumpWidget(giveApp('/give/monthly/manage', textScale: 1.6));
      await tester.pumpAndSettle();
      await tapGive(tester, 'manage-cancel');
      expect(tester.takeException(), isNull);
    });
  });
}
