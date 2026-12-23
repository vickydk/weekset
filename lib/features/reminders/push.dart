import 'dart:async';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';

import '../../core/firebase/firebase_settings.dart';
import '../../core/network/backend.dart';
import '../../core/storage/local_store.dart';

/// What a push says. It never holds a name or anything about the training.
class PushNotice {
  const PushNotice({this.kind = '', this.bookingId = '', this.centerId = ''});

  final String kind;
  final String bookingId;
  final String centerId;
}

/// Alerts the API sends to this phone.
abstract class Push {
  /// Something changed while the app is open. The pages load again, and no
  /// second alert is shown.
  Stream<PushNotice> get arrived;

  /// The person tapped an alert.
  Stream<PushNotice> get opened;

  /// The alert that started the app, once.
  Future<PushNotice?> takeFirst();

  /// The address of this phone, or null when it has none.
  Future<String?> token();

  /// The address changed.
  Stream<String> get renewed;
}

class NoPush implements Push {
  const NoPush();

  @override
  Stream<PushNotice> get arrived => const Stream.empty();
  @override
  Stream<PushNotice> get opened => const Stream.empty();
  @override
  Stream<String> get renewed => const Stream.empty();
  @override
  Future<PushNotice?> takeFirst() async => null;
  @override
  Future<String?> token() async => null;
}

/// Firebase Cloud Messaging. Weekset does not use Firebase to measure anything.
/// The emulator signs people in and sends no push.
class FirebasePush implements Push {
  const FirebasePush._();

  static Push start() => FirebaseSettings.emulator.isEmpty
      ? const FirebasePush._()
      : const NoPush();

  static PushNotice _read(RemoteMessage message) => PushNotice(
    kind: '${message.data['kind'] ?? ''}',
    bookingId: '${message.data['booking_id'] ?? ''}',
    centerId: '${message.data['fitness_center_id'] ?? ''}',
  );

  @override
  Stream<PushNotice> get arrived => FirebaseMessaging.onMessage.map(_read);

  @override
  Stream<PushNotice> get opened =>
      FirebaseMessaging.onMessageOpenedApp.map(_read);

  // The API sends to a token. The newer address needs a change on both sides.
  @override
  // ignore: deprecated_member_use
  Stream<String> get renewed => FirebaseMessaging.instance.onTokenRefresh;

  @override
  Future<PushNotice?> takeFirst() async {
    final first = await FirebaseMessaging.instance.getInitialMessage();
    return first == null ? null : _read(first);
  }

  @override
  Future<String?> token() async {
    try {
      // ignore: deprecated_member_use
      return await FirebaseMessaging.instance.getToken();
    } on Object {
      return null;
    }
  }
}

const _deviceKey = 'device.id';

/// Tells the API where this phone is, in the language of its alerts.
Future<void> registerDevice(
  Backend api,
  LocalStore store,
  Push push,
  String language,
) async {
  final token = await push.token();
  if (token == null) return;
  final json = await api.put('/v1/devices', {
    'token': token,
    'platform': Platform.isIOS ? 'ios' : 'android',
    'language': language,
  });
  await store.write(_deviceKey, json['id'] as String? ?? '');
}

/// The API stops sending this person's alerts to this phone.
Future<void> removeDevice(Backend api, LocalStore store) async {
  final id = await store.read(_deviceKey) ?? '';
  await store.delete(_deviceKey);
  if (id.isNotEmpty) await api.delete('/v1/devices/$id');
}
