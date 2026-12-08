import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth/auth_controller.dart';
import 'lessons_repository.dart';
import 'teaching_models.dart';

/// The teaching-language choice (design 5.27).
///
/// Kept on the device for everyone, and on the server too for a
/// signed-in person, whose stored choice wins so it follows them to a new
/// device. A guest's choice stays on this device only.
class ContentLanguageController extends AsyncNotifier<ContentLanguagePrefs> {
  static const _languagesKey = 'learn.content_languages';
  static const _fallbackKey = 'learn.content_fallback_english';

  @override
  Future<ContentLanguagePrefs> build() async {
    final signedIn = ref.watch(isLoggedInProvider);
    var prefs = await _readLocal();
    try {
      final (stored, available) = await ref
          .read(lessonsRepositoryProvider)
          .contentLanguage();
      if (signedIn && stored != null) {
        prefs = stored;
        await _writeLocal(prefs);
      }
      prefs = prefs.copyWith(available: available);
    } catch (_) {
      // Offline: the device's copy is still a good answer.
    }
    return prefs;
  }

  /// Saves the choice. Throws when the server refuses, after keeping the
  /// device copy, so the screen can say so.
  Future<void> save(ContentLanguagePrefs next) async {
    final current = state.asData?.value ?? const ContentLanguagePrefs();
    final merged = next.copyWith(available: current.available);
    state = AsyncData(merged);
    await _writeLocal(merged);
    if (ref.read(isLoggedInProvider)) {
      await ref.read(lessonsRepositoryProvider).saveContentLanguage(merged);
    }
  }

  Future<ContentLanguagePrefs> _readLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return ContentLanguagePrefs(
        languages: prefs.getStringList(_languagesKey) ?? const [],
        fallbackEnglish: prefs.getBool(_fallbackKey) ?? true,
      );
    } catch (_) {
      return const ContentLanguagePrefs();
    }
  }

  Future<void> _writeLocal(ContentLanguagePrefs value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_languagesKey, value.languages);
      await prefs.setBool(_fallbackKey, value.fallbackEnglish);
    } catch (_) {
      // Not being able to remember a preference is not an error to show.
    }
  }
}

final contentLanguageProvider =
    AsyncNotifierProvider<ContentLanguageController, ContentLanguagePrefs>(
      ContentLanguageController.new,
    );
