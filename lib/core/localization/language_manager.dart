import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';

class LanguageManager extends ChangeNotifier {
  static const String _prefLanguageCode = 'selected_language_code';

  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  LanguageManager() {
    _loadLanguage();
  }

  void _loadLanguage() {
    try {
      final languageCode =
          GetStorage().read(_prefLanguageCode) as String? ?? 'en';
      _locale = Locale(languageCode);
      notifyListeners();
    } catch (_) {
      // Fallback to English
    }
  }

  Future<void> changeLanguage(String languageCode) async {
    _locale = Locale(languageCode);
    notifyListeners();
    try {
      GetStorage().write(_prefLanguageCode, languageCode);
    } catch (_) {
      // Fallback
    }
  }
}
