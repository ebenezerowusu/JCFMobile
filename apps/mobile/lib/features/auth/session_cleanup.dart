import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../activities/activities_repository.dart';
import '../alarm/alarm_controller.dart';
import '../downloads/download_controller.dart';
import '../events/event_reminders.dart';
import '../guidance/guidance_models.dart';
import '../learning/learning_repository.dart';
import '../notifications/push_registration_service.dart';
import '../practice/practice_reminders.dart';
import '../profile/profile_models.dart';
import '../programs/registration_services.dart';
import '../testimonies/testimony_models.dart';

/// Everything a session leaves on the device that must not outlive it.
///
/// Runs on sign-out and when the server ends the session, so the two paths
/// cannot drift. Each step is best effort: a cache that will not clear must
/// never stop someone signing out.
class SessionCleanup {
  SessionCleanup(this._ref);

  final Ref _ref;

  Future<void> run() async {
    await Future.wait([
      // Detaches this install from the person on the server, so pushes
      // meant for them stop arriving on a device they have left.
      _quietly(
        () => _ref.read(pushRegistrationServiceProvider).unregisterDevice(),
      ),
      // Both caches hold per-person data: progress, saves, reminders and
      // registrations.
      _quietly(() => _ref.read(learningRepositoryProvider).clearCache()),
      _quietly(() => _ref.read(activitiesRepositoryProvider).clearCache()),
      // Downloads belong to the account that took them (D-124, D-155),
      // and the alarm's chant goes with them.
      _quietly(
        () => _ref.read(downloadControllerProvider.notifier).deleteAll(),
      ),
      _quietly(() => _ref.read(alarmControllerProvider.notifier).clear()),
      // Practice reminders are the member's own times (D-171).
      _quietly(() => _ref.read(practiceRemindersProvider.notifier).clear()),
      // Event reminders show what this person planned to attend (D-238);
      // consultation reminders live there too (D-262).
      _quietly(() => _ref.read(eventRemindersProvider.notifier).clear()),
      // An unsent guidance letter is private (D-268).
      _quietly(() => _ref.read(guidanceDraftStoreProvider).clear()),
      // So is an unsent testimony (design 17).
      _quietly(() => _ref.read(testimonyDraftStoreProvider).clear()),
      // Programme QR cards saved for offline use carry people's names.
      _quietly(() => _ref.read(registrationCardCacheProvider).clear()),
      // The membership card carries the name, number and photo (20.9);
      // an unsent profile draft is personal too.
      _quietly(() => _ref.read(membershipCardCacheProvider).clear()),
      _quietly(() async => _ref.read(profileDraftProvider.notifier).clear()),
    ]);
  }

  static Future<void> _quietly(Future<void> Function() step) async {
    try {
      await step();
    } catch (_) {}
  }
}

final sessionCleanupProvider = Provider<SessionCleanup>(SessionCleanup.new);
