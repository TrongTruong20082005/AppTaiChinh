import 'package:flutter/material.dart';

import '../../data/local/sqlite_database.dart';

enum AppLanguage { vietnamese, english }

class LanguageProvider extends ChangeNotifier {
  static const _storageKey = 'app_language';

  AppLanguage _language = AppLanguage.vietnamese;
  bool _loaded = false;

  LanguageProvider() {
    load();
  }

  AppLanguage get language => _language;
  bool get isEnglish => _language == AppLanguage.english;
  bool get isVietnamese => _language == AppLanguage.vietnamese;
  bool get loaded => _loaded;

  String get currentCode => isEnglish ? 'en' : 'vi';
  String get currentLabel => isEnglish ? 'English' : 'Tiếng Việt';

  Future<void> load() async {
    try {
      await SqliteDatabase.instance.initialize();
      final raw = await SqliteDatabase.instance.getAppSetting(_storageKey);
      _language = raw == 'en' ? AppLanguage.english : AppLanguage.vietnamese;
    } catch (_) {
      _language = AppLanguage.vietnamese;
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage value) async {
    if (_language == value && _loaded) return;
    _language = value;
    _loaded = true;
    notifyListeners();
    try {
      await SqliteDatabase.instance.setAppSetting(_storageKey, value == AppLanguage.english ? 'en' : 'vi');
    } catch (_) {}
  }
}
