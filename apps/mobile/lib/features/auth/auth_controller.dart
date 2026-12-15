import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_models/jcf_models.dart';

import 'auth_repository.dart';
import 'session_cleanup.dart';

/// Holds the authenticated member (or null for a guest).
class AuthController extends AsyncNotifier<Member?> {
  @override
  Future<Member?> build() {
    return ref.read(authRepositoryProvider).currentMember();
  }

  Future<CodeChallenge> requestCode(String email) =>
      ref.read(authRepositoryProvider).requestCode(email);

  Future<CodeChallenge> signUp({
    required String email,
    required String givenName,
    required String familyName,
  }) =>
      ref.read(authRepositoryProvider).signUp(
            email: email,
            givenName: givenName,
            familyName: familyName,
          );

  Future<CodeChallenge> resend(CodeChallenge challenge) =>
      ref.read(authRepositoryProvider).resend(challenge);

  /// Confirms the code. Throws [AuthFailure] for a wrong or expired code,
  /// leaving the current (guest) state alone so the app does not flicker.
  Future<void> verify(CodeChallenge challenge, String code) async {
    final member =
        await ref.read(authRepositoryProvider).confirm(challenge, code);
    state = AsyncValue.data(member);
  }

  Future<void> logout() async {
    // Cleanup first: unregistering the device may still use the session.
    await ref.read(sessionCleanupProvider).run();
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncValue.data(null);
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, Member?>(AuthController.new);

/// Convenience: is a member currently logged in?
final isLoggedInProvider = Provider<bool>((ref) {
  return ref.watch(authControllerProvider).asData?.value != null;
});
