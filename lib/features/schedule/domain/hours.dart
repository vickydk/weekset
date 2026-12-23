import '../../../core/format/dates.dart';
import '../../../core/network/backend.dart';
import 'booking.dart';

/// One hour a client can ask for, or one the trainer closed for a date.
class OpenHour {
  const OpenHour({
    required this.startsAt,
    required this.endsAt,
    this.closedId = '',
  });

  final DateTime startsAt;
  final DateTime endsAt;

  /// Set when this date is closed. The weekly hour stays.
  final String closedId;

  bool get isOpen => closedId.isEmpty;
  String get time => hourOf(startsAt);

  Map<String, String> get body => {
    'starts_at': stamp(startsAt),
    'ends_at': stamp(endsAt),
  };
}

/// One hour of the weekly template, in the center's time. Sunday is 0. Every
/// window is one session.
class TemplateWindow {
  const TemplateWindow({
    required this.weekday,
    required this.localStart,
    required this.localEnd,
  });

  final int weekday;
  final String localStart;
  final String localEnd;

  Map<String, Object> toJson() => {
    'weekday': weekday,
    'local_start': localStart,
    'local_end': localEnd,
  };

  factory TemplateWindow.fromJson(Map<String, dynamic> json) => TemplateWindow(
    weekday: json['weekday'] as int? ?? 0,
    localStart: json['local_start'] as String? ?? '',
    localEnd: json['local_end'] as String? ?? '',
  );
}

class HoursPage {
  const HoursPage({required this.hours, required this.template});

  /// Open and closed dates, first to last.
  final List<OpenHour> hours;
  final List<TemplateWindow> template;

  List<OpenHour> get open => [
    for (final hour in hours)
      if (hour.isOpen) hour,
  ];

  factory HoursPage.fromJson(Map<String, dynamic> json) => HoursPage(
    hours: [
      for (final row in rowsOf(json, 'windows'))
        OpenHour(
          startsAt: instant(row['starts_at']),
          endsAt: instant(row['ends_at']),
        ),
      for (final row in rowsOf(json, 'closed'))
        OpenHour(
          startsAt: instant(row['starts_at']),
          endsAt: instant(row['ends_at']),
          closedId: row['id'] as String? ?? '',
        ),
    ]..sort((a, b) => a.startsAt.compareTo(b.startsAt)),
    template: [
      for (final row in rowsOf(json, 'template')) TemplateWindow.fromJson(row),
    ],
  );
}

/// The API also sends an hour that runs at [from]. It is not open anymore.
Future<HoursPage> loadHours(Backend api, DateTime from, DateTime to) async {
  final page = HoursPage.fromJson(
    await api.get('/v1/availability?from=${stamp(from)}&to=${stamp(to)}'),
  );
  page.hours.removeWhere((hour) => hour.startsAt.isBefore(from));
  return page;
}

/// "7:00" and "07:00" become "07:00". Null when it is not a time.
String? parseClock(String raw) {
  final match = RegExp(r'^(\d{1,2})[:.](\d{2})$').firstMatch(raw.trim());
  if (match == null) return null;
  final hour = int.parse(match.group(1)!);
  final minute = int.parse(match.group(2)!);
  if (hour > 23 || minute > 59) return null;
  return '${match.group(1)!.padLeft(2, '0')}:${match.group(2)}';
}

int _minutes(String clock) =>
    int.parse(clock.substring(0, 2)) * 60 + int.parse(clock.substring(3));

String _clock(int minutes) =>
    '${'${minutes ~/ 60}'.padLeft(2, '0')}:${'${minutes % 60}'.padLeft(2, '0')}';

/// "07:00 to 09:00" is two sessions of one hour. A range that is not made of
/// whole hours stays one session.
List<TemplateWindow> splitHours(int weekday, String start, String end) {
  final from = _minutes(start);
  final to = _minutes(end);
  if ((to - from) % 60 != 0) {
    return [TemplateWindow(weekday: weekday, localStart: start, localEnd: end)];
  }
  return [
    for (var at = from; at < to; at += 60)
      TemplateWindow(
        weekday: weekday,
        localStart: _clock(at),
        localEnd: _clock(at + 60),
      ),
  ];
}

/// The hours of one weekday the way a person writes them: "07:00–09:00".
List<TemplateWindow> joinHours(List<TemplateWindow> template, int weekday) {
  final day = [
    for (final window in template)
      if (window.weekday == weekday) window,
  ]..sort((a, b) => a.localStart.compareTo(b.localStart));
  final out = <TemplateWindow>[];
  for (final window in day) {
    if (out.isNotEmpty && out.last.localEnd == window.localStart) {
      out.last = TemplateWindow(
        weekday: weekday,
        localStart: out.last.localStart,
        localEnd: window.localEnd,
      );
    } else {
      out.add(window);
    }
  }
  return out;
}
