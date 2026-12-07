import 'package:borrow/core/money.dart';
import 'package:borrow/core/phone.dart';
import 'package:borrow/domain/ledger_math.dart';
import 'package:borrow/domain/models.dart';
import 'package:borrow/domain/reminder.dart';
import 'package:flutter_test/flutter_test.dart';

Entry e(int id, int cid, EntryType t, int amt, DateTime d) => Entry(
    id: id, customerId: cid, type: t, amountMinor: amt, date: d, createdAt: d);

Customer c(int id, String name, [String? phone]) =>
    Customer(id: id, name: name, phone: phone, createdAt: DateTime(2026));

void main() {
  final today = DateTime(2026, 12, 7, 15);
  final yesterday = DateTime(2026, 12, 6);

  group('balance', () {
    test('credit minus payment', () {
      expect(balanceOf([
        e(1, 1, EntryType.credit, 1000, today),
        e(2, 1, EntryType.payment, 250, today),
        e(3, 1, EntryType.credit, 50, today),
      ]), 800);
    });
    test('empty is zero; overpaid is negative', () {
      expect(balanceOf([]), 0);
      expect(balanceOf([e(1, 1, EntryType.payment, 100, today)]), -100);
    });
    test('per customer', () {
      expect(balancesByCustomer([
        e(1, 1, EntryType.credit, 500, today),
        e(2, 2, EntryType.credit, 300, today),
        e(3, 2, EntryType.payment, 300, today),
      ]), {1: 500, 2: 0});
    });
  });

  test('summary counts only positive balances and only today', () {
    final s = summarize([
      e(1, 1, EntryType.credit, 1000, yesterday),
      e(2, 1, EntryType.payment, 200, today),
      e(3, 2, EntryType.credit, 300, DateTime(2026, 12, 7, 9)),
      e(4, 3, EntryType.payment, 50, yesterday), // overpaid, not a debtor
    ], today);
    expect(s.totalOwedMinor, 1100);
    expect(s.debtorCount, 2);
    expect(s.todayCreditMinor, 300);
    expect(s.todayPaymentMinor, 200);
  });

  test('sort by highest debt then name; search by name or phone digits', () {
    final cs = [c(1, 'bea'), c(2, 'Al', '+44 7700 900123'), c(3, 'Cy')];
    final sorted = sortByDebt(cs, {1: 100, 3: 900});
    expect(sorted.map((x) => x.id), [3, 1, 2]);
    expect(search(cs, 'AL').single.id, 2);
    expect(search(cs, '7700900').single.id, 2);
    expect(search(cs, '  '), cs);
  });

  group('money', () {
    test('parse', () {
      expect(parseMinor('12.5', 2), 1250);
      expect(parseMinor('12,50', 2), 1250);
      expect(parseMinor('1 200', 2), 120000);
      expect(parseMinor('0', 2), isNull);
      expect(parseMinor('1.234', 2), isNull);
      expect(parseMinor('abc', 2), isNull);
      expect(parseMinor('500', 0), 500);
    });
    test('format', () {
      expect(formatMoney(123456, 'USD', locale: 'en_US'), r'$1,234.56');
      expect(currencyDigits('JPY'), 0);
    });
  });

  test('phone validation', () {
    expect(isValidPhone('+44 7700 900123'), isTrue);
    expect(isValidPhone('12'), isFalse);
    expect(isValidPhone('call me'), isFalse);
  });

  test('reminder URLs', () {
    expect(whatsappUri('+44 7700-900123', 'Hi Al & co').toString(),
        'https://wa.me/447700900123?text=Hi%20Al%20%26%20co');
    expect(smsUri('+44 7700 900123', 'Hi').toString(), 'sms:+447700900123&body=Hi');
  });
}
