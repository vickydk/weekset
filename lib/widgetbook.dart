import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:widgetbook/widgetbook.dart';

import 'core/l10n/l10n.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/foundations.widgetbook.dart';
import 'widgetbook/client.widgetbook.dart';
import 'widgetbook/sample_club.dart';
import 'widgetbook/sign_in.widgetbook.dart';
import 'widgetbook/staff.widgetbook.dart';
import 'widgetbook/trainer.widgetbook.dart';

/// Catalogue entry. Run with `flutter run -t lib/widgetbook.dart`.
void main() {
  runApp(const WidgetbookApp());
}

class WidgetbookApp extends StatelessWidget {
  const WidgetbookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Widgetbook.material(
      directories: [
        foundationsFolder(),
        _folder('Sign in', signInPages),
        _folder('Client', clientPages),
        _folder('Trainer', trainerPages),
        _folder('Manager and center', staffPages),
      ],
      addons: [
        MaterialThemeAddon(
          themes: [
            WidgetbookTheme(name: 'Weekset Dark', data: AppTheme.dark()),
          ],
        ),
        LocalizationAddon(
          locales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
        ),
      ],
    );
  }
}

/// Each page gets its own navigator, so its links open inside the frame.
WidgetbookFolder _folder(String name, List<SamplePage> pages) =>
    WidgetbookFolder(
      name: name,
      children: [
        for (final (title, page) in pages)
          WidgetbookComponent(
            name: title,
            useCases: [
              WidgetbookUseCase(
                name: 'sample',
                builder: (context) => MaterialApp(
                  debugShowCheckedModeBanner: false,
                  theme: AppTheme.dark(),
                  locale: Localizations.maybeLocaleOf(context),
                  supportedLocales: AppLocalizations.supportedLocales,
                  localizationsDelegates: const [
                    AppLocalizations.delegate,
                    ...GlobalMaterialLocalizations.delegates,
                  ],
                  home: page(),
                ),
              ),
            ],
          ),
      ],
    );
