import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weekset/app.dart';
import 'package:weekset/core/storage/app_settings.dart';
import 'package:weekset/core/storage/local_store.dart';

import 'club.dart';

/// Somebody who uses the app on a real device, with a real network.
extension Hand on WidgetTester {
  Iterable<String> get _words => [
    for (final text in widgetList<Text>(find.byType(Text)))
      text.data ?? text.textSpan?.toPlainText() ?? '',
  ];

  Future<void> _wait([int milliseconds = 200]) =>
      pump(Duration(milliseconds: milliseconds));

  bool has(String text) => find.text(text).evaluate().isNotEmpty;

  /// Waits for the words. Scrolls down when they are below the screen.
  Future<Finder> see(String text, {bool part = false, int seconds = 15}) async {
    final finder = part ? find.textContaining(text) : find.text(text);
    final end = DateTime.now().add(Duration(seconds: seconds));
    var looks = 0;
    while (DateTime.now().isBefore(end)) {
      await _wait();
      if (finder.evaluate().isNotEmpty) return finder;
      final lists = find.byType(Scrollable);
      if (++looks % 5 == 0 && lists.evaluate().isNotEmpty) {
        await drag(lists.first, Offset(0, looks % 40 == 0 ? 2000 : -300));
      }
    }
    fail('"$text" never came. The page shows ${_words.toList()}');
  }

  Future<void> gone(String text, {int seconds = 15}) async {
    final end = DateTime.now().add(Duration(seconds: seconds));
    while (DateTime.now().isBefore(end)) {
      await _wait();
      if (!has(text)) return;
    }
    fail('"$text" is still there. The page shows ${_words.toList()}');
  }

  /// Taps the last of the words: a button and a tab come after the title.
  Future<void> choose(
    String text, {
    bool part = false,
    bool first = false,
  }) async {
    final found = await see(text, part: part);
    final finder = first ? found.first : found.last;
    await ensureVisible(finder);
    // The page may still be sliding in.
    await _wait(600);
    await tap(finder);
    await _wait(600);
  }

  Future<void> write(String hint, String text) async {
    await enterText(find.widgetWithText(TextField, hint), text);
    await _wait();
  }

  Future<void> back() async {
    await pageBack();
    await _wait(600);
  }

  Future<void> start() async {
    final settings = AppSettings(MemoryLocalStore())
      ..language = 'en'
      ..reminders = false;
    await pumpWidget(WeeksetApp(key: UniqueKey(), settings: settings));
    final end = DateTime.now().add(const Duration(seconds: 15));
    while (DateTime.now().isBefore(end)) {
      await _wait();
      if (has('Continue with email')) return;
      for (final tab in ['Profile', 'Branch', 'Center']) {
        if (has(tab) && !has('Sign out')) await choose(tab);
      }
      if (has('Sign out')) await choose('Sign out');
    }
    fail('The first page never came. It shows ${_words.toList()}');
  }

  Future<void> signIn(Club club, String who) async {
    await start();
    await choose('Continue with email');
    final fields = find.byType(TextField);
    await enterText(fields.at(0), club.email(who));
    await enterText(fields.at(1), password);
    await choose('Log in');
    await gone('Forgot password');
  }
}
