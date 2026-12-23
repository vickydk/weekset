import 'package:flutter/foundation.dart';

/// The type of an error and where it happened. Never its message: a message can
/// hold a name, an email or a note.
class CrashReport {
  const CrashReport({required this.type, required this.frames});

  final String type;
  final List<String> frames;

  static CrashReport from(Object error, StackTrace? stack) => CrashReport(
    type: '${error.runtimeType}',
    frames: framesOf('${stack ?? ''}'),
  );

  /// Only "package:weekset/app.dart 10:3" from a stack.
  static List<String> framesOf(String stack) => [
    for (final match in RegExp(
      r'(package:[A-Za-z0-9_./-]+\.dart):(\d+)(?::(\d+))?',
    ).allMatches(stack).take(20))
      '${match.group(1)} ${match.group(2)}:${match.group(3) ?? 0}',
  ];
}

/// Sends every error nobody caught to [send].
void watchCrashes(void Function(CrashReport report) send) {
  final show = FlutterError.onError;
  FlutterError.onError = (details) {
    show?.call(details);
    send(CrashReport.from(details.exception, details.stack));
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    if (kDebugMode) debugPrint('$error\n$stack');
    send(CrashReport.from(error, stack));
    return true;
  };
}
