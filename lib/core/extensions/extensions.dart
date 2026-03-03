import 'package:intl/intl.dart';

extension DateTimeExt on DateTime {
  /// Returns "Mon, Feb 17"
  String get shortLabel => DateFormat('EEE, MMM d').format(this);

  /// Returns "17 Feb 2026"
  String get longLabel => DateFormat('d MMM yyyy').format(this);

  /// Returns "10:30 PM"
  String get timeLabel => DateFormat('h:mm a').format(this);

  /// Returns true if same calendar day as [other]
  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  /// Returns midnight (start of day) for this date
  DateTime get startOfDay => DateTime(year, month, day);

  /// Returns 23:59:59 for this date
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999);
}

extension DurationExt on Duration {
  /// "7h 30m"
  String get hoursMinutes {
    final h = inHours;
    final m = inMinutes.remainder(60);
    return h > 0 ? '${h}h ${m}m' : '${m}m';
  }
}

extension DoubleExt on double {
  /// Rounds to [decimals] places
  double rounded([int decimals = 1]) {
    final factor = 10.0 * decimals;
    return (this * factor).round() / factor;
  }

  /// Formats as percentage "73%"
  String get asPercent => '${(this * 100).round()}%';
}

extension StringExt on String {
  String get capitalize =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}
