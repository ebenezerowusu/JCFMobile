import 'package:dio/dio.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'package:jcf_mobile/features/consultations/consultation_models.dart';
import 'package:jcf_mobile/features/guidance/guidance_models.dart';

/// Fakes for the consultation (design 11) and guidance (design 12)
/// screens: no network, no plugin.

const accra = ConsultationCentre(
  id: '1',
  name: 'Accra Centre',
  area: 'East Legon',
  address: '12 Lagos Avenue',
  phone: '+233302000000',
  latitude: 5.63,
  longitude: -0.16,
  weekdays: [1, 3, 5],
);

const kumasi = ConsultationCentre(
  id: '2',
  name: 'Kumasi Centre',
  area: 'Adum',
  weekdays: [5],
);

Consultation consultation({
  String id = '41',
  ConsultationMode mode = ConsultationMode.onsite,
  ConsultationStatus status = ConsultationStatus.confirmed,
  DateTime? startsAt,
  bool? confirmed,
  DateTime? pendingStart,
  ConsultationProposal? proposal,
  bool canChange = true,
  bool upcoming = true,
  String cancelledBy = '',
  String cancelReason = '',
  String topic = 'practice',
  String note = 'I started sitting every morning in October.',
  ConsultationJoinState? join,
}) {
  final start = startsAt ?? DateTime(2026, 12, 15, 10, 30);
  return Consultation(
    id: id,
    mode: mode,
    status: status,
    date: DateTime(start.year, start.month, start.day),
    startsAt: start,
    confirmed:
        confirmed ??
        (status == ConsultationStatus.confirmed ||
            status == ConsultationStatus.completed),
    pendingStart: pendingStart,
    proposal: proposal,
    centre: mode == ConsultationMode.onsite ? accra : null,
    locationNote: 'Ask at the front desk',
    topic: topic,
    note: note,
    contactPhone: '+233 24 ••• 5678',
    upcoming: upcoming,
    canChange: canChange,
    cancelledBy: cancelledBy,
    cancelReason: cancelReason,
    officePhone: '+233302000000',
    join:
        join ??
        (mode == ConsultationMode.remote
            ? ConsultationJoinState(
                opensAt: start.subtract(consultationJoinLead),
                closesAt: start.add(const Duration(minutes: 30)),
              )
            : null),
    history: [
      ConsultationHistoryEntry(
        kind: 'requested',
        actor: 'member',
        at: DateTime(2026, 12, 3, 9, 12),
      ),
      if (status == ConsultationStatus.confirmed)
        ConsultationHistoryEntry(
          kind: 'confirmed',
          actor: 'office',
          at: DateTime(2026, 12, 4, 11),
        ),
      if (status == ConsultationStatus.proposed)
        ConsultationHistoryEntry(
          kind: 'proposed',
          actor: 'office',
          at: DateTime(2026, 12, 4, 11),
        ),
    ],
    createdAt: DateTime(2026, 12, 3, 9, 12),
  );
}

class FakeConsultationsRepository extends ConsultationsRepository {
  FakeConsultationsRepository() : super(Dio());

  ConsultationOptions optionsValue = const ConsultationOptions(
    remoteAvailable: true,
    remoteWeekdays: [3],
    centres: [accra, kumasi],
    preferredCentreId: '1',
    contactPhone: '+233 24 ••• 5678',
    officePhone: '+233302000000',
  );

  /// Free days of December 2026 (others closed); 24 and 26 full.
  Set<int> freeDays = {5, 8, 10, 12, 15, 17, 19, 22, 29, 31};
  Set<int> fullDays = {24, 26};
  Set<String> takenTimes = {'9:00', '10:00', '11:30', '3:00'};

  List<Consultation> upcoming = [];
  List<Consultation> past = [];
  final details = <String, Consultation>{};
  String? refuseBook;
  String? refuseJoin;

  final booked = <ConsultationDraft>[];
  final rescheduled = <(String, DateTime)>[];
  final cancelled = <(String, String)>[];
  final accepted = <String>[];
  final joins = <String>[];

  @override
  Future<ConsultationOptions> options() async => optionsValue;

  @override
  Future<List<DayAvailability>> month(
    ConsultationMode mode,
    String? centreId,
    DateTime month, {
    String? excluding,
  }) async {
    final days = DateTime(month.year, month.month + 1, 0).day;
    return [
      for (var d = 1; d <= days; d++)
        DayAvailability(
          DateTime(month.year, month.month, d),
          month.month == 12 && freeDays.contains(d)
              ? DayState.free
              : month.month == 12 && fullDays.contains(d)
              ? DayState.full
              : DayState.closed,
        ),
    ];
  }

  @override
  Future<List<ConsultationSlot>> slots(
    ConsultationMode mode,
    String? centreId,
    DateTime day, {
    String? excluding,
  }) async => [
    for (final (h, m) in [
      (9, 0),
      (9, 30),
      (10, 0),
      (10, 30),
      (11, 0),
      (11, 30),
      (14, 0),
      (14, 30),
      (15, 0),
      (15, 30),
    ])
      ConsultationSlot(
        startsAt: DateTime(day.year, day.month, day.day, h, m),
        taken: takenTimes.contains(
          '${h > 12 ? h - 12 : h}:${m.toString().padLeft(2, '0')}',
        ),
      ),
  ];

  @override
  Future<List<Consultation>> list({bool past = false}) async =>
      past ? this.past : upcoming;

  @override
  Future<Consultation> detail(String id) async {
    final c = details[id];
    if (c == null) throw const ConsultationNotFound();
    return c;
  }

  @override
  Future<Consultation> book(ConsultationDraft draft) async {
    booked.add(draft);
    if (refuseBook != null) throw ConsultationRejected(refuseBook!);
    final c = consultation(
      id: '77',
      mode: draft.mode!,
      status: ConsultationStatus.requested,
      startsAt: draft.slot,
      topic: draft.topic,
      note: draft.note,
    );
    details['77'] = c;
    return c;
  }

  @override
  Future<Consultation> reschedule(String id, DateTime startsAt) async {
    rescheduled.add((id, startsAt));
    final old = details[id]!;
    final c = consultation(
      id: id,
      mode: old.mode,
      status: ConsultationStatus.confirmed,
      startsAt: old.startsAt,
      pendingStart: startsAt,
    );
    details[id] = c;
    return c;
  }

  @override
  Future<Consultation> cancel(
    String id, {
    String reason = '',
    String note = '',
  }) async {
    cancelled.add((id, reason));
    final old = details[id]!;
    final c = consultation(
      id: id,
      mode: old.mode,
      status: ConsultationStatus.cancelled,
      startsAt: old.startsAt,
      cancelledBy: 'member',
      cancelReason: reason,
      canChange: false,
      upcoming: false,
    );
    details[id] = c;
    return c;
  }

  @override
  Future<Consultation> accept(String id) async {
    accepted.add(id);
    final old = details[id]!;
    final c = consultation(
      id: id,
      mode: old.mode,
      status: ConsultationStatus.confirmed,
      startsAt: old.proposal!.startsAt,
    );
    details[id] = c;
    return c;
  }

  @override
  Future<ConsultationJoinTicket> join(String id) async {
    joins.add(id);
    if (refuseJoin != null) throw ConsultationRejected(refuseJoin!);
    return const ConsultationJoinTicket(
      url: 'https://meet.google.com/abc-defg-hij',
      officePhone: '+233302000000',
    );
  }
}

// ---------------------------------------------------------------------------
// Guidance
// ---------------------------------------------------------------------------

const guidanceCategories = [
  GuidanceCategory(
    id: '1',
    name: 'My practice',
    description: 'Meditation, focus, the path',
  ),
  GuidanceCategory(
    id: '2',
    name: 'Daily life & work',
    description: 'Work, money, decisions',
  ),
  GuidanceCategory(
    id: '3',
    name: 'Grief & loss',
    description: 'Someone or something lost',
  ),
];

GuidanceRequest guidanceRequest({
  int id = 418,
  String reference = 'G-2026-0418',
  GuidanceKind kind = GuidanceKind.guidance,
  String title = 'Keeping steady at work',
  GuidanceStatus status = GuidanceStatus.withMaster,
  bool replied = false,
  bool replyRead = false,
  bool? helpful,
  GuidanceRef? followUpOf,
  List<GuidanceRef> followUps = const [],
  String closedBy = '',
}) {
  final answered =
      replied ||
      status == GuidanceStatus.answered ||
      status == GuidanceStatus.closed;
  return GuidanceRequest(
    id: '$id',
    reference: reference,
    kind: kind,
    title: title,
    status: status,
    category: 'Daily life & work',
    categoryId: '2',
    createdAt: DateTime(2026, 12, 3, 21, 40),
    withMasterAt: DateTime(2026, 12, 4),
    answeredAt: answered ? DateTime(2026, 12, 14) : null,
    closedAt: status == GuidanceStatus.closed ? DateTime(2026, 12, 15) : null,
    closedBy: closedBy,
    helpful: helpful,
    unreadReplies: answered && !replyRead ? 1 : 0,
    followUpOf: followUpOf,
    followUps: followUps,
    messages: [
      GuidanceMessage(
        id: '1',
        fromMember: true,
        body:
            'Dear Master, since I started the morning sitting, I feel calm at home, but at work I lose that calm within an hour.',
        createdAt: DateTime(2026, 12, 3, 21, 40),
        read: true,
      ),
      if (answered)
        GuidanceMessage(
          id: '2',
          fromMember: false,
          body:
              'The calm you find in the morning is not lost at work; it is only covered.',
          createdAt: DateTime(2026, 12, 14),
          read: replyRead,
          teaching: const SuggestedTeaching(
            slug: 'three-breaths-at-work',
            title: 'Three Breaths at Work',
            durationMinutes: 12,
          ),
        ),
    ],
    canAdd: status.open,
    canWithdraw: status.open,
    canClose: status == GuidanceStatus.answered,
    canFollowUp:
        status == GuidanceStatus.answered || status == GuidanceStatus.closed,
  );
}

/// Holds every member's requests and answers only for [member], as the
/// server does: anyone else's request does not exist (D-266).
class FakeGuidanceRepository extends GuidanceRepository {
  FakeGuidanceRepository() : super(Dio());

  String member = 'kofi';
  final owners = <String, String>{};
  final requests = <String, GuidanceRequest>{};
  final sent = <GuidanceDraft>[];
  final reads = <String>[];
  final additions = <(String, String)>[];
  final withdrawn = <String>[];
  final closed = <(String, bool?)>[];
  final helpful = <(String, bool)>[];

  void put(GuidanceRequest r, {String owner = 'kofi'}) {
    requests[r.id] = r;
    owners[r.id] = owner;
  }

  GuidanceRequest _own(String id) {
    final r = requests[id];
    if (r == null || owners[id] != member) throw const GuidanceNotFound();
    return r;
  }

  @override
  Future<GuidanceOptions> options() async =>
      const GuidanceOptions(categories: guidanceCategories);

  @override
  Future<GuidancePage> list({GuidanceFilter? filter}) async {
    final mine = [
      for (final r in requests.values)
        if (owners[r.id] == member) r,
    ];
    bool pick(GuidanceRequest r) => switch (filter) {
      null => true,
      GuidanceFilter.open => r.status.open,
      GuidanceFilter.answered => r.status == GuidanceStatus.answered,
      GuidanceFilter.closed =>
        r.status == GuidanceStatus.closed ||
            r.status == GuidanceStatus.withdrawn,
    };
    return GuidancePage(
      requests: [
        for (final r in mine)
          if (pick(r)) r,
      ],
      openCount: mine.where((r) => r.status.open).length,
    );
  }

  @override
  Future<GuidanceRequest> detail(String id) async => _own(id);

  @override
  Future<GuidanceRequest> send(GuidanceDraft draft) async {
    sent.add(draft);
    final r = guidanceRequest(
      id: 423,
      reference: 'G-2026-0423',
      kind: draft.kind ?? GuidanceKind.guidance,
      title: draft.title,
      status: GuidanceStatus.sent,
    );
    put(r, owner: member);
    return r;
  }

  @override
  Future<void> markRead(String id) async {
    _own(id);
    reads.add(id);
    requests[id] = requests[id]!.asRead();
  }

  @override
  Future<GuidanceRequest> add(String id, String body) async {
    final r = _own(id);
    additions.add((id, body));
    final updated = GuidanceRequest(
      id: r.id,
      reference: r.reference,
      kind: r.kind,
      title: r.title,
      status: r.status,
      createdAt: r.createdAt,
      messages: [
        ...r.messages,
        GuidanceMessage(
          id: '9',
          fromMember: true,
          body: body,
          createdAt: DateTime(2026, 12, 5),
        ),
      ],
      canAdd: true,
      canWithdraw: true,
    );
    requests[id] = updated;
    return updated;
  }

  @override
  Future<GuidanceRequest> withdraw(String id) async {
    _own(id);
    withdrawn.add(id);
    final r = guidanceRequest(
      id: int.parse(id),
      status: GuidanceStatus.withdrawn,
    );
    requests[id] = r;
    return r;
  }

  @override
  Future<GuidanceRequest> close(String id, {bool? helpful}) async {
    _own(id);
    closed.add((id, helpful));
    final r = guidanceRequest(
      id: int.parse(id),
      status: GuidanceStatus.closed,
      replyRead: true,
      helpful: helpful,
      closedBy: 'member',
    );
    requests[id] = r;
    return r;
  }

  @override
  Future<GuidanceRequest> setHelpful(String id, bool value) async {
    _own(id);
    helpful.add((id, value));
    final r = guidanceRequest(
      id: int.parse(id),
      status: GuidanceStatus.answered,
      replyRead: true,
      helpful: value,
    );
    requests[id] = r;
    return r;
  }
}

class MemoryGuidanceDraftStore implements GuidanceDraftStore {
  GuidanceDraft? saved;
  int clears = 0;

  @override
  Future<GuidanceDraft?> read() async => saved;

  @override
  Future<void> write(GuidanceDraft draft) async => saved = draft;

  @override
  Future<void> clear() async {
    clears++;
    saved = null;
  }
}

List<Override> consultOverrides(
  FakeConsultationsRepository consultations,
  FakeGuidanceRepository guidance,
  MemoryGuidanceDraftStore drafts,
) => [
  consultationsRepositoryProvider.overrideWithValue(consultations),
  guidanceRepositoryProvider.overrideWithValue(guidance),
  guidanceDraftStoreProvider.overrideWithValue(drafts),
];
