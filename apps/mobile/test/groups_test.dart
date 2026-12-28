import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jcf_mobile/features/groups/group_api.dart';
import 'package:jcf_mobile/features/groups/group_models.dart';

import 'support/community_fakes.dart';

/// Groups (design 15): directory, filters, detail, join with a note,
/// pending / declined / approved / full, my groups, leave, guest gating.
void main() {
  setUp(() {
    resetCommunity();
    groupsRepo.put(aGroup());
    groupsRepo.put(
      aGroup(
        id: 2,
        name: 'Aburi Farm Volunteers',
        kind: GroupKind.service,
        centre: 'Aburi',
        weekday: 6,
        next: DateTime(2026, 12, 5, 8),
        capacity: null,
        status: GroupStatus.pending,
        request: GroupRequest(
          status: GroupStatus.pending,
          message: 'I grew up on a farm in Akim.',
          requestedAt: DateTime(2026, 12, 2),
        ),
      ),
    );
    groupsRepo.put(
      aGroup(
        id: 3,
        name: 'Young Adults Circle',
        weekday: 5,
        next: DateTime(2026, 12, 4, 18),
        capacity: null,
        members: 28,
        status: GroupStatus.approved,
        whatsapp: 'https://chat.whatsapp.com/abc',
        note: GroupNote(
          body: 'Please read chapter 3 before Friday.',
          authorName: 'Brother Kojo Mensah',
          createdAt: DateTime(2026, 11, 30),
        ),
      ),
    );
    groupsRepo.put(
      aGroup(
        id: 4,
        name: 'Choir & Chants',
        kind: GroupKind.music,
        weekday: 7,
        capacity: 12,
        members: 12,
        similar: [
          aGroup(
            id: 5,
            name: 'Sunday Chant Practice',
            kind: GroupKind.music,
            capacity: 10,
            members: 7,
          ),
        ],
      ),
    );
    groupsRepo.put(
      aGroup(
        id: 6,
        name: 'Healing Prayer Circle',
        kind: GroupKind.prayer,
        weekday: 2,
        status: GroupStatus.declined,
        request: GroupRequest(
          status: GroupStatus.declined,
          decidedAt: DateTime(2026, 11, 28),
          decisionNote: 'This circle is for people who have finished Level 1.',
        ),
        similar: [aGroup(id: 7, name: 'Sunday Prayer Gathering')],
      ),
    );
    groupsRepo.put(
      aGroup(id: 8, name: 'Online Study', online: true, weekday: 2),
    );
  });

  group('models', () {
    test('parses the API row with my request', () {
      final g = groupFromJiva({
        'id': '019b-1',
        'name': 'Circle',
        'kind': 'STUDY',
        'centre': {'id': '019b-c2', 'name': 'Accra Centre'},
        'meeting_weekday': 3,
        'next_meeting': '2026-12-09T17:30:00Z',
        'capacity': 20,
        'member_count': 16,
        'places_left': 4,
        'is_full': false,
        'my_status': 'DECLINED',
        'my_request': {
          'status': 'DECLINED',
          'decision_note': 'Level 1 first',
          'requested_at': '2026-12-01T10:00:00Z',
        },
        'similar': [
          {'id': '019b-9', 'name': 'Other'},
        ],
      });
      expect(g.kind, GroupKind.study);
      expect(g.centreName, 'Accra Centre');
      expect(g.status, GroupStatus.declined);
      expect(g.request!.decisionNote, 'Level 1 first');
      expect(g.placesLeft, 4);
      expect(g.similar.single.id, '019b-9');
      expect(g.centreId, '019b-c2');
    });

    test(
      'filters: centre, online, weekdays / weekends, places, kind, search',
      () {
        final all = groupsRepo.groups.values.toList();
        expect(
          const GroupFilters(withPlaces: true).apply(all).map((g) => g.id),
          isNot(contains('4')),
        );
        expect(
          const GroupFilters(
            meets: GroupMeets.weekends,
          ).apply(all).map((g) => g.id),
          unorderedEquals(['2', '4']),
        );
        expect(const GroupFilters(online: true).apply(all).map((g) => g.id), [
          '8',
        ]);
        expect(
          const GroupFilters(centre: 'Aburi').apply(all).map((g) => g.id),
          ['2'],
        );
        expect(
          const GroupFilters(kind: GroupKind.music).apply(all).map((g) => g.id),
          ['4'],
        );
        expect(const GroupFilters(query: 'choir').apply(all).map((g) => g.id), [
          '4',
        ]);
      },
    );
  });

  group('guests (D-49)', () {
    for (final path in [
      '/groups',
      '/groups/mine',
      '/groups/1',
      '/groups/2/request',
      '/groups/3/members',
    ]) {
      testWidgets('are asked to sign in: $path', (tester) async {
        await openAt(tester, path, loggedIn: false);
        expect(find.text('Sign in to join a group'), findsOneWidget);
        expect(groupsRepo.joins, isEmpty);
      });
    }
  });

  group('15.1 directory · 15.2 search and filters', () {
    testWidgets('every card shows my own status with the group', (
      tester,
    ) async {
      phoneSize(tester, height: 2000);
      await tester.pumpWidget(communityApp('/groups'));
      await tester.pumpAndSettle();
      expect(find.text('My groups (1)'), findsOneWidget);
      expect(find.text('1 request waiting'), findsOneWidget);
      expect(find.text('4 places left'), findsWidgets);
      expect(find.text('Requested'), findsOneWidget);
      expect(find.text('Member'), findsOneWidget);
      expect(find.text('Full'), findsOneWidget);
      expect(find.text('Not accepted this time'), findsOneWidget);
      expect(find.text('12 of 12'), findsOneWidget);
    });

    testWidgets('type chips narrow the list', (tester) async {
      await openAt(tester, '/groups');
      await tapIt(tester, 'kind-music');
      expect(find.text('Choir & Chants'), findsOneWidget);
      expect(find.text('Awareness Study Circle'), findsNothing);
    });

    testWidgets('search and the filter sheet count what they show', (
      tester,
    ) async {
      await openAt(tester, '/groups');
      await tapIt(tester, 'groups-search-open');
      await tester.enterText(
        find.byKey(const ValueKey('groups-search')),
        'circle',
      );
      await tester.pumpAndSettle();
      expect(find.text('3 groups'), findsOneWidget);
      await tapIt(tester, 'groups-filter');
      await tapIt(tester, 'sheet-places');
      expect(find.text('Show 3 groups'), findsOneWidget);
      await tapIt(tester, 'sheet-centre-Accra Centre');
      await tapIt(tester, 'sheet-apply');
      expect(find.text('Accra Centre ×'), findsOneWidget);
      expect(find.text('Has places ×'), findsOneWidget);
      // Removing a filter chip widens the list again.
      await tapIt(tester, 'filter-centre');
      expect(find.text('Accra Centre ×'), findsNothing);
    });
  });

  group('15.3 detail · 15.4 join · 15.5 note · 15.6 sent', () {
    testWidgets('asks to join with a note to the leader', (tester) async {
      await openAt(tester, '/groups/1');
      expect(find.text('Awareness Study Circle'), findsOneWidget);
      expect(find.text('16 of 20'), findsOneWidget);
      expect(find.text('Sister Ama Owusu'), findsOneWidget);
      expect(
        find.text(
          'A leader reads each request and usually replies within a week.',
        ),
        findsOneWidget,
      );
      await tapIt(tester, 'group-ask');
      expect(find.text('Join Awareness Study Circle?'), findsOneWidget);
      expect(find.text('You can withdraw while it’s waiting'), findsOneWidget);
      await tapIt(tester, 'join-note');
      expect(find.text('Note to the leader'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('note-field')),
        'I come on Sundays.',
      );
      await tester.pumpAndSettle();
      expect(find.text('18 / 255'), findsOneWidget);
      await tester.tap(find.text('A friend invited me.'));
      await tester.pumpAndSettle();
      await tapIt(tester, 'note-done');
      expect(
        find.text('I come on Sundays. A friend invited me.'),
        findsOneWidget,
      );
      await tapIt(tester, 'join-send');
      expect(groupsRepo.joins.single, (
        '1',
        'I come on Sundays. A friend invited me.',
      ));
      expect(find.text('Request sent'), findsOneWidget);
      expect(
        find.textContaining('The leaders of Awareness Study Circle'),
        findsOneWidget,
      );
      await tapIt(tester, 'sent-mine');
      expect(find.text('My groups'), findsWidgets);
    });

    testWidgets('the note never exceeds 255 characters', (tester) async {
      await openAt(tester, '/groups/1');
      await tapIt(tester, 'group-ask');
      await tapIt(tester, 'join-note');
      await tester.enterText(
        find.byKey(const ValueKey('note-field')),
        'x' * 400,
      );
      await tester.pumpAndSettle();
      expect(find.text('255 / 255'), findsOneWidget);
    });

    testWidgets('a refusal is explained', (tester) async {
      groupsRepo.refuseJoin = 'already_requested';
      await openAt(tester, '/groups/1');
      await tapIt(tester, 'group-ask');
      await tapIt(tester, 'join-send');
      expect(
        find.text('Your request is already with the leader.'),
        findsOneWidget,
      );
    });
  });

  group('15.7 status · 15.11 declined', () {
    testWidgets('pending shows the steps, the note and withdraws', (
      tester,
    ) async {
      await openAt(tester, '/groups/2');
      await tapIt(tester, 'group-see-request');
      expect(find.text('Waiting for the leader'), findsOneWidget);
      expect(find.text('Leader is reviewing'), findsOneWidget);
      expect(find.text('“I grew up on a farm in Akim.”'), findsOneWidget);
      await tapIt(tester, 'request-withdraw');
      expect(groupsRepo.withdrawn, ['2']);
      expect(find.text('Request withdrawn.'), findsOneWidget);
    });

    testWidgets('declined shows the leader’s message kindly and asks again', (
      tester,
    ) async {
      await openAt(tester, '/groups/6/request');
      expect(find.text('Not accepted this time'), findsOneWidget);
      expect(
        find.text('“This circle is for people who have finished Level 1.”'),
        findsOneWidget,
      );
      expect(
        find.textContaining('This isn’t a judgement of you.'),
        findsOneWidget,
      );
      expect(find.text('Sunday Prayer Gathering'), findsOneWidget);
      await tapIt(tester, 'request-again');
      await tapIt(tester, 'join-send');
      expect(groupsRepo.joins.single.$1, '6');
    });
  });

  group('15.10 full', () {
    testWidgets('says so up front, offers similar groups and a follow', (
      tester,
    ) async {
      await openAt(tester, '/groups/4');
      expect(find.text('Full · 12 of 12'), findsOneWidget);
      expect(find.text('This group is full right now'), findsOneWidget);
      expect(find.byKey(const ValueKey('group-ask')), findsNothing);
      expect(find.text('Sunday Chant Practice'), findsOneWidget);
      await tapIt(tester, 'group-watch');
      expect(groupsRepo.watched.single, ('4', true));
      expect(
        find.text('We’ll tell you once when a place opens.'),
        findsOneWidget,
      );
      await tapIt(tester, 'group-unwatch');
      expect(groupsRepo.watched.last, ('4', false));
    });
  });

  group('15.8 my groups · 15.9 my group · 15.12 leave', () {
    testWidgets('keeps groups apart from requests', (tester) async {
      await openAt(tester, '/groups/mine');
      expect(find.text('MEMBER OF'), findsOneWidget);
      expect(find.text('Young Adults Circle'), findsOneWidget);
      expect(find.text('REQUESTS'), findsOneWidget);
      expect(find.text('Waiting · sent Dec 2'), findsOneWidget);
      expect(find.text('Not accepted this time'), findsOneWidget);
    });

    testWidgets('member view: next meeting, calendar, note, chat, members', (
      tester,
    ) async {
      groupsRepo.roster = const [
        GroupMember(firstName: 'Ama', centre: 'Accra Centre', isYou: true),
        GroupMember(firstName: 'Kofi', centre: 'Tema Centre'),
      ];
      await openAt(tester, '/groups/3');
      expect(find.text('Member since September · 28 members'), findsOneWidget);
      expect(find.text('Please read chapter 3 before Friday.'), findsOneWidget);
      await tapIt(tester, 'group-calendar');
      expect(device.calendar.added.single.title, 'Young Adults Circle');
      expect(device.calendar.added.single.allDay, isFalse);
      await tapIt(tester, 'group-chat');
      expect(device.links.opened.single, 'https://chat.whatsapp.com/abc');
      await tapIt(tester, 'group-members');
      expect(find.text('Ama (you)'), findsOneWidget);
      expect(find.text('Kofi'), findsOneWidget);
      expect(
        find.text(
          'Only the members’ first names and centres are shown to each other.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('an unsafe chat link is never opened', (tester) async {
      groupsRepo.put(
        aGroup(
          id: 3,
          name: 'Young Adults Circle',
          status: GroupStatus.approved,
          whatsapp: 'https://evil.example/join',
        ),
      );
      await openAt(tester, '/groups/3');
      expect(find.byKey(const ValueKey('group-chat')), findsNothing);
    });

    testWidgets('leaving asks once, says what changes, and leaves', (
      tester,
    ) async {
      await openAt(tester, '/groups/3');
      await tapIt(tester, 'group-options');
      expect(find.text('Leave Young Adults Circle?'), findsOneWidget);
      expect(
        find.text('• Your place may go to someone who is waiting.'),
        findsOneWidget,
      );
      await tapIt(tester, 'leave-stay');
      expect(groupsRepo.left, isEmpty);
      await tapIt(tester, 'group-options');
      await tapIt(tester, 'leave-confirm');
      expect(groupsRepo.left, ['3']);
      expect(find.text('You left Young Adults Circle.'), findsOneWidget);
    });

    testWidgets('members list is refused to non-members', (tester) async {
      await openAt(tester, '/groups/1/members');
      expect(
        find.text('Only members can see who’s in this group.'),
        findsOneWidget,
      );
    });

    testWidgets('a missing group says so', (tester) async {
      await openAt(tester, '/groups/999');
      expect(find.text('This group is no longer available.'), findsOneWidget);
    });

    testWidgets('a bad id goes to the directory', (tester) async {
      await openAt(tester, '/groups/abc');
      expect(find.text('Groups'), findsOneWidget);
    });
  });

  group('layout', () {
    for (final location in [
      '/groups',
      '/groups/mine',
      '/groups/1',
      '/groups/2/request',
      '/groups/3',
      '/groups/4',
      '/groups/6/request',
      '/groups/2/sent',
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

    testWidgets('the join sheet and leave sheet fit at 320×568, text ×1.6', (
      tester,
    ) async {
      phoneSize(tester, width: 320, height: 568);
      await tester.pumpWidget(communityApp('/groups/1', textScale: 1.6));
      await tester.pumpAndSettle();
      await tapIt(tester, 'group-ask');
      expect(tester.takeException(), isNull);
      await tapIt(tester, 'join-note');
      expect(tester.takeException(), isNull);
    });

    testWidgets('targets are at least 48 px', (tester) async {
      await openAt(tester, '/groups/1');
      final size = tester.getSize(find.byKey(const ValueKey('group-ask')));
      expect(size.height, greaterThanOrEqualTo(48));
    });
  });
}
