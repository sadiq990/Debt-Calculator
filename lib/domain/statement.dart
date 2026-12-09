import 'models.dart';

/// Plain-text account statement to share with a customer (WhatsApp, Messages…).
/// Oldest entry first so it reads like a ledger.
String buildStatement({
  required String title,
  required List<Entry> entries,
  required String Function(int minor) money,
  required String Function(DateTime date) date,
  required String footer,
  String? dueLine,
}) {
  final sorted = [...entries]..sort((a, b) {
      final d = a.date.compareTo(b.date);
      return d != 0 ? d : a.createdAt.compareTo(b.createdAt);
    });
  final lines = <String>[title, ''];
  for (final e in sorted) {
    final sign = e.type == EntryType.credit ? '+' : '−';
    final note = e.note == null || e.note!.isEmpty ? '' : '  ${e.note}';
    lines.add('${date(e.date)}  $sign${money(e.amountMinor)}$note');
  }
  lines
    ..add('')
    ..add(footer);
  if (dueLine != null) lines.add(dueLine);
  return lines.join('\n');
}
