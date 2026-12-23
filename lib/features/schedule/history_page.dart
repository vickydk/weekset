import 'client_week.dart';

/// One page of finished sessions. An empty [nextBefore] is the last page.
class HistoryPage {
  const HistoryPage({required this.bookings, required this.nextBefore});

  final List<WeekBooking> bookings;
  final String nextBefore;

  factory HistoryPage.fromJson(Map<String, dynamic> json) {
    return HistoryPage(
      bookings: [
        for (final raw in json['bookings'] as List<dynamic>? ?? [])
          WeekBooking.fromJson(raw as Map<String, dynamic>),
      ],
      nextBefore: json['next_before'] as String? ?? '',
    );
  }
}
