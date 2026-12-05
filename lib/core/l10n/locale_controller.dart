import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const languagePreferenceKey = 'chatok.language';

final languagePreferencesProvider = Provider<SharedPreferences?>((ref) => null);

final localeProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

class LocaleController extends Notifier<Locale> {
  @override
  Locale build() {
    final saved = ref
        .watch(languagePreferencesProvider)
        ?.get(languagePreferenceKey);
    return Locale(saved == 'bn' ? 'bn' : 'en');
  }

  Future<void> setLanguageCode(String code) async {
    final language = code == 'bn' ? 'bn' : 'en';
    final preferences = ref.read(languagePreferencesProvider);
    state = Locale(language);
    if (preferences != null) {
      try {
        await preferences.setString(languagePreferenceKey, language);
      } catch (error) {
        debugPrint('Could not save language preference: $error');
      }
    }
  }

  Future<void> toggle() =>
      setLanguageCode(state.languageCode == 'bn' ? 'en' : 'bn');
}
