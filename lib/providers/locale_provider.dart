import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class LocaleProvider extends ChangeNotifier {
  final StorageService _storageService = StorageService();

  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  /// Initialize locale from storage
  void loadLocale() {
    final languageCode = _storageService.getLanguage();
    _locale = Locale(languageCode);
    notifyListeners();
  }

  /// Change locale
  Future<void> setLocale(Locale locale) async {
    if (_locale != locale) {
      _locale = locale;
      await _storageService.setLanguage(locale.languageCode);
      notifyListeners();
    }
  }
}
