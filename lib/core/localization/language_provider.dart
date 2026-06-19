import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provider to manage app language/locale.
///
/// Persists the selected locale to SharedPreferences so it survives a full
/// app restart. The default is English on first launch.
class LanguageProvider extends ChangeNotifier {
  static const String _prefsKey = 'app_locale_code';

  Locale _locale = const Locale('en');

  LanguageProvider() {
    _loadSavedLocale();
  }

  Locale get locale => _locale;
  bool get isUrdu => _locale.languageCode == 'ur';
  bool get isEnglish => _locale.languageCode == 'en';

  Future<void> _loadSavedLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_prefsKey);
      if (code == 'en' || code == 'ur') {
        _locale = Locale(code!);
        notifyListeners();
      }
    } catch (_) {
      // If prefs are unavailable, keep the in-memory default.
    }
  }

  Future<void> _persist(String code) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, code);
    } catch (_) {
      // Non-fatal: in-memory locale still applies for this session.
    }
  }

  /// Toggle between English and Urdu
  void toggleLanguage() {
    _locale = isEnglish ? const Locale('ur') : const Locale('en');
    notifyListeners();
    _persist(_locale.languageCode);
  }

  /// Set specific language
  void setLanguage(String languageCode) {
    if (languageCode == 'en' || languageCode == 'ur') {
      _locale = Locale(languageCode);
      notifyListeners();
      _persist(languageCode);
    }
  }

  /// Get language display name
  String get currentLanguageName => isUrdu ? 'اردو' : 'English';
  String get otherLanguageName => isUrdu ? 'English' : 'اردو';
}
