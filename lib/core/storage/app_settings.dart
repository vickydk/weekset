import 'package:flutter/widgets.dart';

import 'local_store.dart';

/// Choices that belong to this phone. They stay after signing out.
class AppSettings extends ChangeNotifier {
  AppSettings(this._store);

  final LocalStore _store;

  static const _languageKey = 'setting.language';
  static const _remindersKey = 'setting.reminders';

  /// `system`, `id` or `en`.
  String language = 'system';

  /// Null until the person answered the question about reminders.
  bool? reminders;

  Locale? get locale => language == 'system' ? null : Locale(language);

  /// The language the app shows now.
  String get spoken {
    if (language != 'system') return language;
    final phone =
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    return phone == 'id' ? 'id' : 'en';
  }

  Future<void> load() async {
    final saved = await _store.read(_languageKey);
    if (saved == 'id' || saved == 'en') language = saved!;
    final asked = await _store.read(_remindersKey);
    reminders = asked == null ? null : asked == 'on';
    notifyListeners();
  }

  Future<void> setLanguage(String next) async {
    language = next;
    notifyListeners();
    await _store.write(_languageKey, next);
  }

  Future<void> setReminders(bool on) async {
    reminders = on;
    notifyListeners();
    await _store.write(_remindersKey, on ? 'on' : 'off');
  }
}
