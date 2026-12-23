import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../schedule/session_policy.dart';
import '../schedule/session_rules_screen.dart';
import 'domain/session_balance.dart';
import 'presentation/balance_card.dart';
import 'presentation/balance_entry_dialog.dart';
import 'presentation/balance_view.dart';

WidgetbookFolder balanceFolder() {
  return WidgetbookFolder(
    name: 'Balance and rules',
    children: [
      WidgetbookComponent(
        name: 'BalanceView',
        useCases: [
          WidgetbookUseCase(
            name: 'PT',
            builder: (_) => _page(
              BalanceView(
                balance: _balance,
                onStart: () {},
                onAdd: () {},
                onCorrect: () {},
                onValidUntil: () {},
              ),
            ),
          ),
          WidgetbookUseCase(
            name: 'client',
            builder: (_) => _page(
              BalanceView(
                balance: _balance,
                rules: _policy.summary,
                onReport: (_) {},
              ),
            ),
          ),
          WidgetbookUseCase(
            name: 'not started, PT',
            builder: (_) =>
                _page(BalanceView(balance: _empty, onStart: () {})),
          ),
          WidgetbookUseCase(
            name: 'not started, client',
            builder: (_) => _page(const BalanceView(balance: _empty)),
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'BalanceCard',
        useCases: [
          WidgetbookUseCase(
            name: 'default',
            builder: (_) =>
                _page(BalanceCard(balance: _balance, onOpen: () {})),
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'BalanceEntryDialog',
        useCases: [
          for (final reason in ['opening', 'added', 'correction'])
            WidgetbookUseCase(
              name: reason,
              builder: (_) => _page(BalanceEntryDialog(reason: reason)),
            ),
        ],
      ),
      WidgetbookComponent(
        name: 'SessionRulesScreen',
        useCases: [
          WidgetbookUseCase(
            name: 'default',
            builder: (_) => _app(
              SessionRulesScreen(
                onLoad: () async => _policy,
                onSave: (_) async {},
              ),
            ),
          ),
          WidgetbookUseCase(
            name: 'error',
            builder: (_) => _app(
              SessionRulesScreen(
                onLoad: () async => throw Exception('no connection'),
                onSave: (_) async {},
              ),
            ),
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'ConfirmDialog',
        useCases: [
          WidgetbookUseCase(
            name: 'no-show',
            builder: (_) => _page(
              const ConfirmDialog(
                title: 'Maya Chen did not come?',
                message: 'With your rules, this session counts.',
                confirm: 'No-show',
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

const _policy = SessionPolicy(
  cutoffHours: 12,
  lateCancelCounts: true,
  noShowCounts: true,
);

const _empty = SessionBalance(started: false, left: 0);

const _balance = SessionBalance(
  started: true,
  left: 9,
  validUntil: '2027-03-31',
  entries: [
    BalanceEntry(
      id: '2',
      delta: -1,
      reason: 'completed',
      left: 9,
      sessionStartsAt: '2026-12-28T00:00:00Z',
    ),
    BalanceEntry(
      id: '1',
      delta: 10,
      reason: 'opening',
      left: 10,
      note: 'Ten sessions from December',
      createdAt: '2026-12-23T05:00:00Z',
    ),
  ],
);

Widget _app(Widget home) => MaterialApp(theme: AppTheme.dark(), home: home);

Widget _page(Widget child) => _app(Scaffold(body: SafeArea(child: child)));
