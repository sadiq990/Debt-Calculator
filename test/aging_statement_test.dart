import 'package:borrow/domain/aging.dart';
import 'package:borrow/domain/models.dart';
import 'package:borrow/domain/statement.dart';
import 'package:flutter_test/flutter_test.dart';

Entry e(int id, EntryType t, int amt, DateTime d, [String? note]) =>
    Entry(id: id, customerId: 1, type: t, amountMinor: amt, date: d, note: note, createdAt: d);

void main() {
  final now = DateTime(2026, 12, 9, 15);

  group('debtSince', () {
    test('null when nothing is owed', () {
      expect(
          debtSince([
            e(1, EntryType.credit, 100, DateTime(2026, 1, 1)),
            e(2, EntryType.payment, 100, DateTime(2026, 1, 2)),
          ]),
          isNull);
    });
    test('last payment date when owed and paid before', () {
      expect(
          debtSince([
            e(1, EntryType.credit, 500, DateTime(2026, 10, 1)),
            e(2, EntryType.payment, 100, DateTime(2026, 10, 20)),
            e(3, EntryType.credit, 50, DateTime(2026, 11, 5)),
          ]),
          DateTime(2026, 10, 20));
    });
    test('first credit date when never paid', () {
      expect(
          debtSince([
            e(1, EntryType.credit, 500, DateTime(2026, 11, 2)),
            e(2, EntryType.credit, 5, DateTime(2026, 11, 30)),
          ]),
          DateTime(2026, 11, 2));
    });
  });

  group('status', () {
    final old = [e(1, EntryType.credit, 500, DateTime(2026, 11, 1))]; // 38 days
    final fresh = [e(1, EntryType.credit, 500, DateTime(2026, 12, 1))]; // 8 days

    test('no due date: overdue after 30 quiet days', () {
      expect(debtStatus(entries: old, dueDate: null, now: now).overdue, isTrue);
      expect(debtStatus(entries: old, dueDate: null, now: now).quietDays, 38);
      expect(debtStatus(entries: fresh, dueDate: null, now: now).overdue, isFalse);
    });
    test('due date decides when set: future = not overdue, past = overdue, today = not yet', () {
      expect(debtStatus(entries: old, dueDate: DateTime(2026, 12, 20), now: now).overdue, isFalse);
      expect(debtStatus(entries: fresh, dueDate: DateTime(2026, 12, 8), now: now).overdue, isTrue);
      expect(debtStatus(entries: fresh, dueDate: DateTime(2026, 12, 9), now: now).overdue, isFalse);
    });
    test('never overdue when nothing is owed', () {
      final paid = [...old, e(2, EntryType.payment, 500, DateTime(2026, 11, 2))];
      expect(debtStatus(entries: paid, dueDate: DateTime(2026, 1, 1), now: now).overdue, isFalse);
    });
  });

  test('statement: title, oldest to newest lines, notes, balance and due date', () {
    final text = buildStatement(
      title: 'Corner Market · Statement for Aylin',
      entries: [
        e(2, EntryType.payment, 2000, DateTime(2026, 12, 3)),
        e(1, EntryType.credit, 5000, DateTime(2026, 12, 1), 'rice, oil'),
      ],
      money: (m) => '\$${(m / 100).toStringAsFixed(2)}',
      date: (d) => '${d.month}/${d.day}',
      footer: 'Balance owed: \$30.00',
      dueLine: 'Promised to pay on 12/15.',
    );
    expect(text.split('\n'), [
      'Corner Market · Statement for Aylin',
      '',
      '12/1  +\$50.00  rice, oil',
      '12/3  −\$20.00',
      '',
      'Balance owed: \$30.00',
      'Promised to pay on 12/15.',
    ]);
  });
}
