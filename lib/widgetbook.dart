import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import 'core/theme/app_theme.dart';
import 'core/widgets/app_shell.widgetbook.dart';
import 'core/widgets/foundations.widgetbook.dart';
import 'features/auth/auth.widgetbook.dart';
import 'features/balance/balance.widgetbook.dart';
import 'features/people/people.widgetbook.dart';
import 'features/schedule/availability.widgetbook.dart';
import 'features/session_log/session_log.widgetbook.dart';
import 'features/shell/shell.widgetbook.dart';
import 'features/trainer/trainer.widgetbook.dart';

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
        WidgetbookFolder(
          name: 'App',
          children: [
            WidgetbookComponent(
              name: 'AppShell',
              useCases: [
                WidgetbookUseCase(
                  name: 'default',
                  builder: buildAppShellUseCase,
                ),
              ],
            ),
          ],
        ),
        foundationsFolder(),
        authFolder(),
        peopleFolder(),
        availabilityFolder(),
        balanceFolder(),
        sessionLogFolder(),
        trainerFolder(),
        shellFolder(),
      ],
      addons: [
        MaterialThemeAddon(
          themes: [
            WidgetbookTheme(name: 'Weekset Dark', data: AppTheme.dark()),
          ],
        ),
      ],
    );
  }
}
