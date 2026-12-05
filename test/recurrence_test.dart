import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/core/recurrence.dart';
import 'package:mizan/data/models.dart';

void main() {
  group('nextOccurrenceAfter', () {
    test('daily and weekly step by calendar days', () {
      expect(
        nextOccurrenceAfter(
          DateTime(2026, 12, 5),
          DateTime(2026, 12, 5),
          RecurrenceFrequency.daily,
        ),
        DateTime(2026, 12, 6),
      );
      expect(
        nextOccurrenceAfter(
          DateTime(2026, 12, 31),
          DateTime(2026, 12, 31),
          RecurrenceFrequency.daily,
        ),
        DateTime(2027, 1, 1),
      );
      expect(
        nextOccurrenceAfter(
          DateTime(2026, 12, 5),
          DateTime(2026, 12, 5),
          RecurrenceFrequency.weekly,
        ),
        DateTime(2026, 12, 12),
      );
    });

    test('monthly clamps to short months but keeps the anchor day', () {
      final anchor = DateTime(2026, 1, 31);
      final feb = nextOccurrenceAfter(
        anchor,
        anchor,
        RecurrenceFrequency.monthly,
      );
      expect(feb, DateTime(2026, 2, 28));
      final mar = nextOccurrenceAfter(feb, anchor, RecurrenceFrequency.monthly);
      expect(mar, DateTime(2026, 3, 31));
      final apr = nextOccurrenceAfter(mar, anchor, RecurrenceFrequency.monthly);
      expect(apr, DateTime(2026, 4, 30));
      expect(
        addMonthsClamped(DateTime(2026, 1, 31), 13),
        DateTime(2027, 2, 28),
      );
    });

    test('yearly clamps leap days', () {
      final anchor = DateTime(2024, 2, 29);
      expect(
        nextOccurrenceAfter(anchor, anchor, RecurrenceFrequency.yearly),
        DateTime(2025, 2, 28),
      );
      expect(
        nextOccurrenceAfter(
          DateTime(2027, 2, 28),
          anchor,
          RecurrenceFrequency.yearly,
        ),
        DateTime(2028, 2, 29),
      );
    });
  });

  group('dueDatesUntil', () {
    test('includes the as-of day and stops after it', () {
      final dates = dueDatesUntil(
        nextDueOn: DateTime(2026, 10, 1),
        startOn: DateTime(2026, 10, 1),
        frequency: RecurrenceFrequency.monthly,
        asOf: DateTime(2026, 12, 5),
      );
      expect(dates, [
        DateTime(2026, 10, 1),
        DateTime(2026, 11, 1),
        DateTime(2026, 12, 1),
      ]);

      expect(
        dueDatesUntil(
          nextDueOn: DateTime(2026, 12, 6),
          startOn: DateTime(2026, 10, 1),
          frequency: RecurrenceFrequency.monthly,
          asOf: DateTime(2026, 12, 5),
        ),
        isEmpty,
      );

      expect(
        dueDatesUntil(
          nextDueOn: DateTime(2026, 12, 5),
          startOn: DateTime(2026, 12, 5),
          frequency: RecurrenceFrequency.monthly,
          asOf: DateTime(2026, 12, 5),
        ),
        [DateTime(2026, 12, 5)],
      );
    });

    test('weekly catches up multiple missed periods', () {
      final dates = dueDatesUntil(
        nextDueOn: DateTime(2026, 11, 7),
        startOn: DateTime(2026, 11, 7),
        frequency: RecurrenceFrequency.weekly,
        asOf: DateTime(2026, 12, 5),
      );
      expect(dates.length, 5);
      expect(dates.last, DateTime(2026, 12, 5));
    });
  });

  group('scheduleLabel', () {
    test('describes each frequency', () {
      expect(
        scheduleLabel(DateTime(2026, 12, 5), RecurrenceFrequency.daily),
        'Every day',
      );
      expect(
        scheduleLabel(DateTime(2026, 12, 5), RecurrenceFrequency.weekly),
        'Every Saturday',
      );
      expect(
        scheduleLabel(DateTime(2026, 12, 5), RecurrenceFrequency.monthly),
        'Monthly on the 5th',
      );
      expect(
        scheduleLabel(DateTime(2026, 12, 1), RecurrenceFrequency.monthly),
        'Monthly on the 1st',
      );
      expect(
        scheduleLabel(DateTime(2026, 12, 22), RecurrenceFrequency.monthly),
        'Monthly on the 22nd',
      );
      expect(
        scheduleLabel(DateTime(2026, 12, 13), RecurrenceFrequency.monthly),
        'Monthly on the 13th',
      );
      expect(
        scheduleLabel(DateTime(2026, 1, 11), RecurrenceFrequency.yearly),
        'Yearly on Jan 11',
      );
    });
  });
}
