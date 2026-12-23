import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/l10n/l10n.dart';
import 'core/network/backend.dart';
import 'core/routing/deep_link.dart';
import 'core/storage/app_settings.dart';
import 'core/storage/local_store.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_api.dart';
import 'features/auth/auth_gate.dart';
import 'features/auth/firebase_sign_in.dart';
import 'features/auth/session_backend.dart';
import 'features/auth/session_controller.dart';
import 'features/auth/sign_in.dart';
import 'features/reminders/push.dart';
import 'features/reminders/reminders.dart';
import 'features/shell/role_shell.dart';

class WeeksetApp extends StatefulWidget {
  const WeeksetApp({
    this.api,
    this.signIn,
    this.store,
    this.settings,
    this.reminders = const NoReminders(),
    this.push = const NoPush(),
    this.link,
    this.onReady,
    super.key,
  });

  final AuthApi? api;

  /// Firebase when it is left out.
  final SignIn? signIn;
  final LocalStore? store;
  final AppSettings? settings;
  final Reminders reminders;
  final Push push;

  /// The link that opened the app. The phone's own when it is left out.
  final String? link;

  /// Hands over a way to call the API as the signed-in person.
  final void Function(Backend? Function() signedIn)? onReady;

  @override
  State<WeeksetApp> createState() => _WeeksetAppState();
}

class _WeeksetAppState extends State<WeeksetApp> with WidgetsBindingObserver {
  final _navigator = GlobalKey<NavigatorState>();
  late final LocalStore _store = widget.store ?? const SecureLocalStore();
  late final AppSettings _settings = widget.settings ?? AppSettings(_store);
  late final SessionController _session = SessionController(
    api: widget.api ?? AuthApi(),
    signIn: widget.signIn ?? FirebaseSignIn(),
    store: _store,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.onReady?.call(
      () => _session.profile == null
          ? null
          : SessionBackend(_session, centerId: ''),
    );
    if (widget.settings == null) unawaited(_settings.load());
    unawaited(_session.restore());
    final link =
        widget.link ??
        WidgetsBinding.instance.platformDispatcher.defaultRouteName;
    WidgetsBinding.instance.addPostFrameCallback((_) => _follow(link));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _session.dispose();
    if (widget.settings == null) _settings.dispose();
    super.dispose();
  }

  /// A link while the app is open.
  @override
  Future<bool> didPushRouteInformation(RouteInformation information) async {
    _follow('${information.uri}');
    // A link never becomes a route of its own, also when it is not ours.
    return true;
  }

  void _follow(String raw) {
    final link = DeepLink.parse(raw);
    if (link is JoinLink) _session.openInvite(link.token);
  }

  @override
  Widget build(BuildContext context) {
    MaterialPageRoute<void> home() => MaterialPageRoute(
      builder: (_) => AuthGate(
        session: _session,
        shell: (_) => RoleShell(
          session: _session,
          settings: _settings,
          reminders: widget.reminders,
          push: widget.push,
        ),
      ),
    );
    return ListenableBuilder(
      listenable: _settings,
      builder: (context, _) => MaterialApp(
        title: 'Weekset',
        navigatorKey: _navigator,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark(),
        locale: _settings.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        localeListResolutionCallback: (wanted, _) =>
            Locale(wanted?.firstOrNull?.languageCode == 'id' ? 'id' : 'en'),
        onGenerateInitialRoutes: (_) => [home()],
        onGenerateRoute: (_) => home(),
      ),
    );
  }
}
