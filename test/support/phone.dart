import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weekset/core/l10n/l10n.dart';
import 'package:weekset/core/theme/app_theme.dart';

/// Opens [page] above an empty first page, so it can close itself.
Future<void> openPage(
  WidgetTester tester,
  Widget page, {
  String language = 'en',
}) async {
  tallPhone(tester);
  final navigator = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    MaterialApp(
      navigatorKey: navigator,
      theme: AppTheme.dark(),
      locale: Locale(language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: const Scaffold(body: Text('page before')),
    ),
  );
  navigator.currentState!.push(MaterialPageRoute<void>(builder: (_) => page));
  await tester.pumpAndSettle();
}

/// Tall enough to show a whole page without scrolling.
void tallPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

extension Phone on WidgetTester {
  Future<void> tapText(String text) {
    final found = find.text(text);
    return tapOn(found.evaluate().isEmpty ? found : found.last);
  }

  Future<void> tapOn(Finder finder) async {
    if (finder.evaluate().isEmpty) {
      final words = [
        for (final text in widgetList<Text>(find.byType(Text))) text.data,
      ];
      fail('Nothing to tap: $finder. The page shows $words');
    }
    await tap(finder);
    await pumpAndSettle();
  }

  /// Types into the field with this hint.
  Future<void> type(String hint, String text) async {
    await enterText(find.widgetWithText(TextField, hint), text);
    await pump();
  }
}
