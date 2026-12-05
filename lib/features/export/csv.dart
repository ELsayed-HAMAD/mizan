import 'package:intl/intl.dart';

import '../../core/format.dart';
import '../../data/models.dart';

/// Serialises every transaction to CSV. Amounts are plain decimals and the
/// type column distinguishes income from expense, which keeps the sheet
/// pivot friendly.
String buildTransactionsCsv(
  List<TransactionRecord> transactions,
  Map<int, Category> categories,
  String currency,
) {
  String escape(String value) {
    if (value.contains(RegExp('[",\n\r]'))) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  final buffer = StringBuffer('Date,Type,Category,Amount,Currency,Note\r\n');
  for (final tx in transactions) {
    buffer.write(
      [
        isoDay(tx.occurredOn),
        tx.type.label,
        escape(categories[tx.categoryId]?.name ?? 'Uncategorized'),
        (tx.amountCents / 100).toStringAsFixed(2),
        escape(currency),
        escape(tx.note),
      ].join(','),
    );
    buffer.write('\r\n');
  }
  return buffer.toString();
}

String exportFileName(DateTime now) =>
    'mizan-export-${DateFormat('yyyyMMdd-HHmm').format(now)}.csv';
