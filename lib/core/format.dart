import 'package:intl/intl.dart';

String _currency({required String symbol}) => symbol;

/// Formats integer cents as a money string, e.g. `$12.40`.
///
/// When [signed] is true, positive values get a leading `+` so income and
/// expense rows can render `+$/−$` consistently.
String formatMoney(int cents, {required String symbol, bool signed = false}) {
  final formatter = NumberFormat.currency(
    locale: 'en_US',
    symbol: _currency(symbol: symbol),
    decimalDigits: 2,
  );
  final body = formatter.format(cents.abs() / 100);
  if (cents < 0) return '-$body';
  if (signed && cents > 0) return '+$body';
  return body;
}

/// Compact form for tight chart labels, e.g. `1.2K`.
String formatMoneyCompact(int cents, {required String symbol}) {
  final value = cents / 100;
  if (value.abs() < 1000) {
    return formatMoney(cents, symbol: symbol);
  }
  final formatter = NumberFormat.compactCurrency(
    locale: 'en_US',
    symbol: symbol,
    decimalDigits: 1,
  );
  return formatter.format(value);
}

/// Parses user input like `1,250.50` into integer cents. Returns null when the
/// input is not a valid positive amount.
int? parseAmountToCents(String raw) {
  final cleaned = raw.replaceAll(',', '').replaceAll(' ', '').trim();
  if (cleaned.isEmpty) return null;
  final value = double.tryParse(cleaned);
  if (value == null || value <= 0 || value.isNaN || value.isInfinite) {
    return null;
  }
  return (value * 100).round();
}

/// Amount text shown inside editors, without trailing `.00`.
String amountForInput(int cents) {
  final value = cents / 100;
  if (value == value.roundToDouble()) return value.round().toString();
  return value.toStringAsFixed(2);
}

DateTime firstOfMonth(DateTime date) => DateTime(date.year, date.month);

DateTime addMonths(DateTime month, int delta) =>
    DateTime(month.year, month.month + delta);

String monthLabel(DateTime month) => DateFormat('MMMM yyyy').format(month);

String monthShortLabel(DateTime month) => DateFormat('MMM yyyy').format(month);

String isoDay(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

/// Day header label used in grouped transaction lists.
String dayLabel(DateTime day, {DateTime? today}) {
  final now = today ?? DateTime.now();
  final d = DateTime(day.year, day.month, day.day);
  final t = DateTime(now.year, now.month, now.day);
  final diff = t.difference(d).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  return DateFormat('EEE, MMM d').format(d);
}

String shortDate(DateTime date) => DateFormat('MMM d').format(date);
