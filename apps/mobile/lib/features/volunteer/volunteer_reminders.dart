import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../events/event_reminders.dart';
import 'volunteer_models.dart';

/// Shift reminders (16.5 "We'll remind you the day before", D-287): set by
/// the app itself for a confirmed shift still ahead, a day before it
/// starts. They reuse the event reminders (ids 7400–7799, kept on the
/// device, cleared at sign-out) under a key no activity or consultation
/// can have. A waiting, cancelled or past sign-up has none.

const volunteerReminderLeads = {ReminderLead.oneDay};

/// Activities are positive, programme entries small negatives, and
/// consultations sit at −(10⁹ + id); shifts sit below them all.
const volunteerReminderKeyBase = 2000000000;

int volunteerReminderKey(int signupId) =>
    -(volunteerReminderKeyBase + signupId);

/// Whether [s] should have a reminder at [now].
bool wantsReminder(VolSignup s, DateTime now) =>
    s.status == SignupStatus.confirmed && s.shift.startsAt.isAfter(now);

/// Makes the device match [signups]: on for each confirmed shift ahead,
/// off for anything else. Never asks for notification permission, unless
/// [askPermission] (the sign-up tap itself).
Future<void> syncVolunteerReminders(
  Ref ref,
  Iterable<VolSignup> signups, {
  bool askPermission = false,
}) async {
  final reminders = ref.read(eventRemindersProvider.notifier);
  final now = ref.read(eventClockProvider)();
  await reminders.ensureLoaded();
  for (final s in signups) {
    final key = volunteerReminderKey(s.id);
    try {
      if (wantsReminder(s, now)) {
        final existing = ref.read(eventRemindersProvider).reminders[key];
        if (existing != null && existing.startsAt == s.shift.startsAt) {
          continue;
        }
        await reminders.saveFor(
          eventId: key,
          title: s.opportunity.title,
          startsAt: s.shift.startsAt,
          allDay: false,
          route: '/volunteer/shifts/${s.id}',
          leads: volunteerReminderLeads,
          askPermission: askPermission,
        );
      } else {
        await reminders.remove(key);
      }
    } catch (_) {
      // A reminder that cannot be set never breaks the screen.
    }
  }
}

/// Lets widgets call [syncVolunteerReminders] with their own ref.
final volunteerReminderSyncProvider =
    Provider<Future<void> Function(Iterable<VolSignup>, {bool askPermission})>(
      (ref) =>
          (list, {bool askPermission = false}) =>
              syncVolunteerReminders(ref, list, askPermission: askPermission),
    );
