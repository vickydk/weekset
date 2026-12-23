import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weekset/app.dart';
import 'package:weekset/core/storage/app_settings.dart';
import 'package:weekset/core/storage/local_store.dart';
import 'package:weekset/core/widgets/app_tab_bar.dart';
import 'package:weekset/core/widgets/locked_screen.dart';
import 'package:weekset/features/auth/auth_api.dart';
import 'package:weekset/features/auth/sign_in.dart';
import 'package:weekset/features/reminders/reminders.dart';
import 'package:weekset/features/shell/role_shell.dart';
import 'package:weekset/widgetbook/sample_club.dart';
import 'package:weekset/widgetbook/sample_sign_in.dart';

import 'support/phone.dart';

const _token = '0123456789abcdef0123456789abcdef';

/// The whole API over HTTP. The sample club answers what this does not know.
class _Server {
  _Server({this.role = '', this.member = false, this.centers = 1});

  String role;
  bool member;
  int centers;
  bool used = false;
  bool down = false;
  Map<String, dynamic> workspace = {};
  final club = SampleClub();
  final centerHeaders = <String?>[];

  Map<String, dynamic> get _me => {
    'id': 'user',
    'email': 'user@harbor.club',
    'display_name': 'Rio Santos',
    'account_type': role,
    'memberships': [
      if (member)
        for (final (id, name) in const [
          ('gym', 'Anytime'),
          ('north', 'North Gym'),
        ].take(centers))
          {
            'role': role,
            'status': 'active',
            'fitness_center_id': id,
            'center_name': name,
          },
    ],
  };

  Future<http.Response> handle(http.Request request) async {
    http.Response json(int status, Object body) => http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
    http.Response refuse(int status, String code) => json(status, {
      'error': {'code': code, 'message': code},
    });
    final call = '${request.method} ${request.url.path}';
    if (down) throw http.ClientException('no connection');
    switch (call) {
      case 'POST /v1/trainer-workspaces':
        workspace = jsonDecode(request.body) as Map<String, dynamic>;
        role = 'trainer';
        member = true;
        return json(201, _me);
      case 'POST /v1/auth/signup':
        role = (jsonDecode(request.body) as Map)['account_type'] as String;
        return json(201, _me);
      case 'POST /v1/auth/login':
        return role.isEmpty ? refuse(404, 'no_account') : json(200, _me);
      case 'GET /v1/client-invites/preview':
        return used || request.url.queryParameters['token'] != _token
            ? refuse(400, 'invite_used')
            : json(200, {
                'trainer_name': 'Alex Rivera',
                'workplace_name': 'Anytime',
              });
      case 'POST /v1/client-invites/accept':
        member = true;
        return http.Response('', 204);
      case 'GET /v1/me':
        return json(200, _me);
    }
    centerHeaders.add(request.headers['X-Weekset-Center']);
    return json(
      200,
      await club.send(
        request.method,
        request.url.toString().replaceFirst('http://api.test', ''),
      ),
    );
  }
}

class _Alerts extends NoReminders {
  final log = <String>[];
  var planned = <PlannedReminder>[];

  @override
  Future<bool> ask() async => true;
  @override
  Future<bool> allowed() async => true;
  @override
  Future<void> clear() async => log.add('clear');
  @override
  Future<void> plan(
    List<PlannedReminder> alerts,
    ReminderWords Function(PlannedReminder) words,
  ) async {
    log.add('plan');
    planned = alerts;
  }
}

Future<void> _open(
  WidgetTester tester,
  _Server server, {
  bool signedIn = false,
  String link = '/',
  LocalStore? store,
  AppSettings? settings,
  Reminders reminders = const NoReminders(),
  bool answered = true,
  SampleSignIn? signIn,
}) async {
  tallPhone(tester);
  final phone = store ?? MemoryLocalStore();
  final choices = settings ?? AppSettings(phone);
  // The question about reminders has its own test.
  if (answered) await choices.setReminders(false);
  await tester.pumpWidget(
    WeeksetApp(
      api: AuthApi(
        client: MockClient(server.handle),
        baseUrl: 'http://api.test',
      ),
      signIn:
          signIn ??
          SampleSignIn(
            current: signedIn
                ? const SignedInPerson(
                    id: 'user',
                    email: 'user@harbor.club',
                    hasPassword: true,
                  )
                : null,
          ),
      store: phone,
      settings: choices,
      reminders: reminders,
      link: link,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a new client joins from the link on one page', (tester) async {
    final server = _Server();
    await _open(tester, server, link: 'weekset://join?token=$_token');
    expect(find.text('Join Alex Rivera'), findsOneWidget);
    expect(server.member, isFalse);
    await tester.type('Maya Chen', 'Nia');
    await tester.type('maya@harbor.club', 'nia@harbor.club');
    await tester.type('At least 8 characters', 'long-enough');
    await tester.tapText('Join Alex');
    expect(server.role, 'client');
    expect(server.member, isTrue);
    expect(find.byType(RoleShell), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('a used link says so and joins nobody', (tester) async {
    final server = _Server()..used = true;
    await _open(tester, server, link: 'weekset://join?token=$_token');
    expect(find.text('Ask for a new link'), findsOneWidget);
    expect(server.member, isFalse);
  });

  testWidgets('a trainer cannot join a trainer', (tester) async {
    final server = _Server(role: 'trainer', member: true);
    await _open(
      tester,
      server,
      signedIn: true,
      link: 'weekset://join?token=$_token',
    );
    expect(find.text('A trainer account'), findsOneWidget);
    await tester.tapText('Keep this account');
    expect(find.byType(RoleShell), findsOneWidget);
  });

  testWidgets('a trainer starts alone and lands on Today', (tester) async {
    final server = _Server();
    await _open(tester, server);
    await tester.tapText('Create account');
    expect(find.text('Manager'), findsNothing);
    await tester.tapText('Trainer');
    final fields = find.byType(TextField);
    for (final (index, text) in const [
      'Rio',
      'Anytime',
      'rio@harbor.club',
      'short',
    ].indexed) {
      await tester.enterText(fields.at(index), text);
    }
    if (fields.evaluate().length > 4) {
      await tester.enterText(fields.at(4), 'Asia/Jakarta');
    }
    await tester.tapText('Create account');
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    expect(server.workspace, isEmpty);
    await tester.enterText(fields.at(3), 'long-enough');
    await tester.tapText('Create account');
    expect(find.text("Rio's day"), findsOneWidget);
    expect(server.workspace['workplace_name'], 'Anytime');
  });

  testWidgets('a wrong password says so', (tester) async {
    await _open(tester, _Server(role: 'client', member: true));
    await tester.tapText('Continue with email');
    await tester.type('maya@harbor.club', 'maya@harbor.club');
    await tester.type('Password', 'nope-nope');
    await tester.tapOn(find.widgetWithText(FilledButton, 'Log in'));
    expect(
      find.text('The email or the password is not right.'),
      findsOneWidget,
    );
  });

  testWidgets('a new person from Google chooses a role and starts', (
    tester,
  ) async {
    final server = _Server();
    final signIn = SampleSignIn(
      hasGoogle: true,
      googlePerson: const SignedInPerson(
        id: 'rio',
        email: 'rio@harbor.club',
        name: 'Rio Santos',
      ),
    );
    await _open(tester, server, signIn: signIn);
    await tester.tapText('Continue with Google');
    expect(find.textContaining('rio@harbor.club'), findsOneWidget);
    await tester.tapText('Trainer');
    expect(find.text('Password'), findsNothing);
    expect(find.text('Rio Santos'), findsOneWidget);
    await tester.type('Harbor Club', 'Anytime');
    if (find.byType(TextField).evaluate().length > 2) {
      await tester.type('Asia/Jakarta', 'Asia/Jakarta');
    }
    await tester.tapText('Create account');
    expect(find.text("Rio's day"), findsOneWidget);
    await tester.tapText('Profile');
    expect(find.text('Change password'), findsNothing);
  });

  testWidgets('closing the Google window changes nothing', (tester) async {
    await _open(tester, _Server(), signIn: SampleSignIn(hasGoogle: true));
    await tester.tapText('Continue with Google');
    expect(find.text('Your week, with your trainer.'), findsOneWidget);
    expect(find.textContaining('Try again'), findsNothing);
  });

  testWidgets('a client joins with Google from the link', (tester) async {
    final server = _Server();
    await _open(
      tester,
      server,
      link: 'weekset://join?token=$_token',
      signIn: SampleSignIn(
        hasGoogle: true,
        googlePerson: const SignedInPerson(
          id: 'nia',
          email: 'nia@harbor.club',
          name: 'Nia',
        ),
      ),
    );
    await tester.tapText('Continue with Google');
    expect(find.text('Nia'), findsOneWidget);
    expect(server.member, isFalse, reason: 'joining needs its own yes');
    await tester.tapText('Join Alex');
    expect(server.role, 'client');
    expect(find.byType(RoleShell), findsOneWidget);
  });

  testWidgets('no signal after the first half of an account is no dead end', (
    tester,
  ) async {
    final server = _Server();
    await _open(tester, server, link: 'weekset://join?token=$_token');
    await tester.type('Maya Chen', 'Nia');
    await tester.type('maya@harbor.club', 'Nia@harbor.club');
    await tester.type('At least 8 characters', 'long-enough');
    server.down = true;
    await tester.tapText('Join Alex');
    expect(find.textContaining('No connection'), findsOneWidget);
    server.down = false;
    await tester.tapText('Join Alex');
    expect(find.byType(RoleShell), findsOneWidget);
  });

  testWidgets('a reset link is sent in the language of the app', (
    tester,
  ) async {
    final signIn = SampleSignIn();
    await _open(tester, _Server(), signIn: signIn);
    await tester.tapText('Continue with email');
    await tester.tapText('Forgot password?');
    await tester.type('maya@harbor.club', 'maya@harbor.club');
    await tester.tapText('Send reset link');
    expect(signIn.resets, ['maya@harbor.club en']);
    expect(find.text('Check your email'), findsOneWidget);
  });

  testWidgets('nobody without a membership sees a menu', (tester) async {
    await _open(tester, _Server(role: 'trainer'), signedIn: true);
    expect(find.byType(LockedScreen), findsOneWidget);
    expect(find.byType(AppTabBar), findsNothing);
  });

  for (final (role, tabs) in const [
    ('client', ['Home', 'Schedule', 'History', 'Profile']),
    ('trainer', ['Today', 'Hours', 'Clients', 'Profile']),
    ('manager', ['Today', 'People', 'Schedule', 'Branch']),
    ('center_admin', ['Today', 'Branches', 'People', 'Center']),
  ]) {
    testWidgets('a $role sees their own tabs', (tester) async {
      await _open(tester, _Server(role: role, member: true), signedIn: true);
      expect(tester.widget<AppTabBar>(find.byType(AppTabBar)).items, tabs);
      for (final tab in tabs) {
        await tester.tapOn(
          find.descendant(of: find.byType(AppTabBar), matching: find.text(tab)),
        );
        expect(tester.takeException(), isNull, reason: tab);
      }
    });
  }

  testWidgets('another center brings its own week', (tester) async {
    final server = _Server(role: 'client', member: true, centers: 2);
    await _open(tester, server, signedIn: true);
    expect(find.text('ANYTIME'), findsOneWidget);
    await tester.tapText('Profile');
    await tester.tapText('Anytime');
    server.centerHeaders.clear();
    await tester.tapText('North Gym');
    await tester.tapText('Home');
    expect(find.text('NORTH GYM'), findsOneWidget);
    expect(server.centerHeaders.last, 'north');
  });

  testWidgets('the language changes at once and stays on this phone', (
    tester,
  ) async {
    final store = MemoryLocalStore();
    await _open(
      tester,
      _Server(role: 'client', member: true),
      signedIn: true,
      store: store,
    );
    await tester.tapText('Profile');
    await tester.tapText('Language');
    await tester.tapText('Bahasa Indonesia');
    await tester.tapText('Save');
    expect(find.text('Beranda'), findsOneWidget);
    final next = AppSettings(store);
    await next.load();
    expect(next.language, 'id');
  });

  testWidgets('signing out stops the alerts and drops the drafts', (
    tester,
  ) async {
    final store = MemoryLocalStore();
    final alerts = _Alerts();
    await _open(
      tester,
      _Server(role: 'client', member: true),
      signedIn: true,
      store: store,
      reminders: alerts,
    );
    await tester.tapText('Profile');
    alerts.log.clear();
    await store.write('draft.log.user.b1', '{}');
    await tester.tapText('Sign out');
    expect(find.text('Not sent yet'), findsOneWidget);
    expect(find.byType(RoleShell, skipOffstage: false), findsOneWidget);
    await tester.tapText('Sign out and delete them');
    expect(alerts.log, contains('clear'));
    expect(await store.all('draft.'), isEmpty);
    expect(find.text('Your week, with your trainer.'), findsOneWidget);
  });

  testWidgets('reminders are asked for once and then planned', (tester) async {
    // The next session is always tomorrow here.
    final server = _SoonServer();
    final alerts = _Alerts();
    await _open(
      tester,
      server,
      signedIn: true,
      reminders: alerts,
      answered: false,
    );
    expect(find.text('Get a reminder?'), findsOneWidget);
    await tester.tapText('Turn on reminders');
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Get a reminder?'), findsNothing);
    expect(alerts.planned, isNotEmpty);
  });
}

class _SoonServer extends _Server {
  _SoonServer() : super(role: 'client', member: true);

  @override
  Future<http.Response> handle(http.Request request) {
    if (request.url.path != '/v1/bookings') return super.handle(request);
    final at = DateTime.now().add(const Duration(days: 2));
    return Future.value(
      http.Response(
        jsonEncode({
          'bookings': [
            {
              'id': 'soon',
              'status': 'confirmed',
              'trainer_name': 'Alex Rivera',
              'starts_at': at.toUtc().toIso8601String(),
              'ends_at': at
                  .add(const Duration(hours: 1))
                  .toUtc()
                  .toIso8601String(),
            },
          ],
        }),
        200,
      ),
    );
  }
}
