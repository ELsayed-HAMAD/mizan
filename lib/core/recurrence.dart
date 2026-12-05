import 'dart:math' as math;

import 'package:intl/intl.dart';

import '../data/models.dart';

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

int daysInMonthOf(int year, int month) => DateTime(year, month + 1, 0).day;

DateTime addMonthsClamped(DateTime date, int months) {
  final firstOfTarget = DateTime(date.year, date.month + months);
  final day = math.min(date.day, daysInMonthOf(firstOfTarget.year, firstOfTarget.month));
  return DateTime(firstOfTarget.year, firstOfTarget.month, day);
}

/// Next occurrence strictly after [previous].
///
/// Monthly and yearly rules keep the anchor day from [anchor] but clamp it to
/// short months, for example a rule anchored on the 31st lands on Feb 28 and
/// returns to the 31st in March.
DateTime nextOccurrenceAfter(
  DateTime previous,
  DateTime anchor,
  RecurrenceFrequency frequency,
) {
  final prev = dateOnly(previous);
  switch (frequency) {
    case RecurrenceFrequency.daily:
      return DateTime(prev.year, prev.month, prev.day + 1);
    case RecurrenceFrequency.weekly:
      return DateTime(prev.year, prev.month, prev.day + 7);
    case RecurrenceFrequency.monthly:
      final firstOfTarget = DateTime(prev.year, prev.month + 1);
      final day = math.min(
        dateOnly(anchor).day,
        daysInMonthOf(firstOfTarget.year, firstOfTarget.month),
      );
      return DateTime(firstOfTarget.year, firstOfTarget.month, day);
    case RecurrenceFrequency.yearly:
      var year = prev.year + 1;
      var day = math.min(anchor.day, daysInMonthOf(year, anchor.month));
      var candidate = DateTime(year, anchor.month, day);
      if (!candidate.isAfter(prev)) {
        year += 1;
        day = math.min(anchor.day, daysInMonthOf(year, anchor.month));
        candidate = DateTime(year, anchor.month, day);
      }
      return candidate;
  }
}

/// Every due date from [nextDueOn] through [asOf], inclusive.
///
/// The [limit] guards against runaway loops from malformed rules.
List<DateTime> dueDatesUntil({
  required DateTime nextDueOn,
  required DateTime startOn,
  required RecurrenceFrequency frequency,
  required DateTime asOf,
  int limit = 200,
}) {
  final dates = <DateTime>[];
  var cursor = dateOnly(nextDueOn);
  final stop = dateOnly(asOf);
  while (!cursor.isAfter(stop) && dates.length < limit) {
    dates.add(cursor);
    cursor = nextOccurrenceAfter(cursor, startOn, frequency);
  }
  return dates;
}

const List<String> _weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

String _ordinal(int day) {
  if (day % 100 >= 11 && day % 100 <= 13) return '${day}th';
  switch (day % 10) {
    case 1:
      return '${day}st';
    case 2:
      return '${day}nd';
    case 3:
      return '${day}rd';
    default:
      return '${day}th';
  }
}

/// Human readable schedule, for example "Monthly on the 5th".
String scheduleLabel(DateTime startOn, RecurrenceFrequency frequency) {
  switch (frequency) {
    case RecurrenceFrequency.daily:
      return 'Every day';
    case RecurrenceFrequency.weekly:
      return 'Every ${_weekdayNames[startOn.weekday - 1]}';
    case RecurrenceFrequency.monthly:
      return 'Monthly on the ${_ordinal(startOn.day)}';
    case RecurrenceFrequency.yearly:
      return 'Yearly on ${DateFormat('MMM d').format(startOn)}';
  }
}
