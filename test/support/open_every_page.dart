import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weekset/core/l10n/l10n.dart';
import 'package:weekset/core/theme/app_theme.dart';
import 'package:weekset/widgetbook/sample_club.dart';

/// Opens every page of the catalogue on a small phone. A text that does not
/// fit, a failed load or a missing word fails here.
void openEveryPage(List<SamplePage> pages) {
  for (final (name, page) in pages) {
    testWidgets('$name fits', (tester) async {
      for (final (language, size, scale) in const [
        ('en', Size(390, 844), 1.0),
        ('id', Size(390, 844), 1.0),
        ('id', Size(320, 640), 1.0),
        ('en', Size(390, 844), 2.0),
        ('id', Size(390, 844), 2.0),
      ]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await _open(tester, page, language, scale);
        expect(
          tester.takeException(),
          isNull,
          reason: '$language, $size, text $scale',
        );
        expect(find.byType(CircularProgressIndicator), findsNothing);
      }
    });
  }
}

Future<void> _open(
  WidgetTester tester,
  Widget Function() page,
  String language,
  double scale,
) async {
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      theme: AppTheme.dark(),
      locale: Locale(language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: page(),
    ),
  );
  await tester.pumpAndSettle();
}
