import 'package:intl/intl.dart';

extension DateTimeX on DateTime {
  /// Returns a date-only key string: `yyyy-MM-dd`.
  String get dateKey => DateFormat('yyyy-MM-dd').format(this);

  /// Returns a short display string: `Mon, Jan 6`.
  String get shortDisplay => DateFormat('EEE, MMM d').format(this);

  /// Returns a medium display string: `January 6, 2025`.
  String get mediumDisplay => DateFormat('MMMM d, yyyy').format(this);

  /// Returns just the day name: `Monday`.
  String get dayName => DateFormat('EEEE').format(this);

  /// Returns just the short day name: `Mon`.
  String get shortDayName => DateFormat('EEE').format(this);

  /// Returns just the month + day: `Jan 6`.
  String get monthDay => DateFormat('MMM d').format(this);

  /// Whether this date is today (ignores time).
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Whether this date is yesterday.
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  /// Returns a [DateTime] with time zeroed out (midnight).
  DateTime get dateOnly => DateTime(year, month, day);

  /// Whether this date is the same calendar day as [other].
  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  /// Returns a list of [DateTime] objects for the 7 days ending today.
  static List<DateTime> lastSevenDays() {
    final today = DateTime.now().dateOnly;
    return List.generate(7, (i) => today.subtract(Duration(days: 6 - i)));
  }

  /// Returns a list of [DateTime] objects for the current week (Mon–Sun).
  static List<DateTime> currentWeek() {
    final today = DateTime.now().dateOnly;
    final monday = today.subtract(Duration(days: today.weekday - 1));
    return List.generate(7, (i) => monday.add(Duration(days: i)));
  }
}
