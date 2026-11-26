import 'package:intl/intl.dart';

/// Date helpers for bucketing transactions into Today / Yesterday / date.
class DateGrouping {
  DateGrouping._();

  static final DateFormat _dayMonth = DateFormat('d MMM yyyy');
  static final DateFormat _time = DateFormat('h:mm a');
  static final DateFormat _monthShort = DateFormat('MMM');

  /// Label for a date relative to today.
  static String bucketLabel(DateTime date) {
    final now = DateTime.now();
    final d = DateTime(date.year, date.month, date.day);
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(d).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return _dayMonth.format(date);
  }

  static String time(DateTime date) => _time.format(date);
  static String monthShort(DateTime date) => _monthShort.format(date);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool isSameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;

  /// First day of the month that is [monthsAgo] months before [from].
  static DateTime monthStart(DateTime from, {int monthsAgo = 0}) {
    return DateTime(from.year, from.month - monthsAgo, 1);
  }
}
