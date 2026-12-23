import 'dart:async';

import 'package:app_settings/app_settings.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'reminders.dart';

/// Alerts the phone keeps by itself, so they need no connection. Android may
/// show one a few minutes late, and then no exact-alarm permission is needed.
class PhoneReminders implements Reminders {
  PhoneReminders();

  static const _coming = 'coming';
  static const _move = 'move';
  static const _channel = 'sessions';

  final _plugin = FlutterLocalNotificationsPlugin();
  final _answers =
      StreamController<(String booking, ReminderAnswer answer)>.broadcast();
  Future<void>? _starting;

  /// The alert that opened the app, until somebody reads it.
  (String, ReminderAnswer)? _first;

  Stream<(String booking, ReminderAnswer answer)> get answers =>
      _answers.stream;

  (String, ReminderAnswer)? takeFirst() {
    final first = _first;
    _first = null;
    return first;
  }

  Future<void> start({String coming = '', String move = ''}) =>
      _starting ??= _start(coming, move);

  Future<void> _start(String coming, String move) async {
    await _plugin.initialize(
      settings: InitializationSettings(
        android: const AndroidInitializationSettings('ic_stat_weekset'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
          notificationCategories: [
            DarwinNotificationCategory(
              _channel,
              actions: [
                DarwinNotificationAction.plain(
                  _coming,
                  coming,
                  options: {DarwinNotificationActionOption.foreground},
                ),
                DarwinNotificationAction.plain(
                  _move,
                  move,
                  options: {DarwinNotificationActionOption.foreground},
                ),
              ],
            ),
          ],
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        final answer = _read(response);
        if (answer != null) _answers.add(answer);
      },
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    final response = launch?.notificationResponse;
    if ((launch?.didNotificationLaunchApp ?? false) && response != null) {
      _first = _read(response);
    }
  }

  (String, ReminderAnswer)? _read(NotificationResponse response) {
    final booking = response.payload ?? '';
    if (booking.isEmpty) return null;
    return (
      booking,
      switch (response.actionId) {
        _coming => ReminderAnswer.coming,
        _move => ReminderAnswer.move,
        _ => ReminderAnswer.open,
      },
    );
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  @override
  Future<bool> ask() async {
    final android = await _android?.requestNotificationsPermission();
    final ios = await _ios?.requestPermissions(alert: true, sound: true);
    return android ?? ios ?? false;
  }

  @override
  Future<bool> allowed() async {
    final android = await _android?.areNotificationsEnabled();
    final ios = await _ios?.checkPermissions();
    return android ?? ios?.isEnabled ?? false;
  }

  @override
  Future<void> openPhoneSettings() =>
      AppSettings.openAppSettings(type: AppSettingsType.notification);

  @override
  Future<void> clear() => _plugin.cancelAll();

  @override
  Future<void> plan(
    List<PlannedReminder> alerts,
    ReminderWords Function(PlannedReminder) words,
  ) async {
    await _plugin.cancelAllPendingNotifications();
    for (final alert in alerts) {
      final text = words(alert);
      await _plugin.zonedSchedule(
        id: alert.id,
        // An instant, so a change of the phone's time zone does not move it.
        scheduledDate: tz.TZDateTime.from(alert.at.toUtc(), tz.UTC),
        title: text.title,
        body: text.body,
        payload: alert.booking.id,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channel,
            'Weekset',
            importance: Importance.high,
            priority: Priority.high,
            actions: [
              AndroidNotificationAction(
                _coming,
                text.coming,
                showsUserInterface: true,
              ),
              AndroidNotificationAction(
                _move,
                text.move,
                showsUserInterface: true,
              ),
            ],
          ),
          iOS: const DarwinNotificationDetails(categoryIdentifier: _channel),
        ),
      );
    }
  }
}
