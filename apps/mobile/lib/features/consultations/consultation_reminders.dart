import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../events/event_reminders.dart';
import 'consultation_models.dart';

/// Consultation reminders (design 11.16, D-262): set by the app itself, a
/// day before and 15 minutes before a confirmed time. They reuse the event
/// reminders (ids 7400–7799, kept on the device, cleared at sign-out) under
/// a key no activity can have, so nothing collides. Their words say when
/// and where — never the topic or the note.

/// The leads a consultation reminds at.
const consultationReminderLeads = {
  ReminderLead.oneDay,
  ReminderLead.fifteenMinutes,
};

/// Activity ids are positive and programme entries small negatives
/// (D-236); consultations sit far below both.
const consultationReminderKeyBase = 1000000000;

int consultationReminderKey(int consultationId) =>
    -(consultationReminderKeyBase + consultationId);

/// The reminder's title: "Consultation · Accra Centre" or "· video call".
String consultationReminderTitle(AppLocalizations t, Consultation c) =>
    t.consultReminderTitle(
      c.remote ? t.consultVideoCall : (c.centre?.name ?? t.consultInPerson),
    );

/// Schedules or clears the reminders of [consultations] so the device
/// matches what the server says: on for a confirmed time still ahead,
/// off for anything else. Never asks for notification permission.
Future<void> syncConsultationReminders(
  Ref ref,
  AppLocalizations t,
  Iterable<Consultation> consultations,
) async {
  final reminders = ref.read(eventRemindersProvider.notifier);
  final now = ref.read(eventClockProvider)();
  await reminders.ensureLoaded();
  for (final c in consultations) {
    final key = consultationReminderKey(c.id);
    try {
      if (c.hasConfirmedTimeAfter(now)) {
        final existing = ref.read(eventRemindersProvider).reminders[key];
        if (existing != null &&
            existing.startsAt == c.startsAt &&
            existing.leads.length == consultationReminderLeads.length) {
          continue;
        }
        await reminders.saveFor(
          eventId: key,
          title: consultationReminderTitle(t, c),
          startsAt: c.startsAt!,
          allDay: false,
          route: '/consultations/${c.id}',
          leads: consultationReminderLeads,
          askPermission: false,
        );
      } else {
        await reminders.remove(key);
      }
    } catch (_) {
      // A reminder that cannot be set never breaks the screen.
    }
  }
}

/// Lets widgets call [syncConsultationReminders] with their own ref.
final consultationReminderSyncProvider =
    Provider<Future<void> Function(AppLocalizations, Iterable<Consultation>)>(
      (ref) =>
          (t, list) => syncConsultationReminders(ref, t, list),
    );
