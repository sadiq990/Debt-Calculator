import 'package:borrow/data/backend.dart';
import 'package:borrow/data/backup_codec.dart';
import 'package:borrow/data/database.dart';
import 'package:borrow/data/drift_backend.dart';
import 'package:borrow/data/memory_backend.dart';
import 'package:borrow/domain/models.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

final t0 = DateTime(2026, 12, 7, 10);

Snapshot sample() => Snapshot(
      customers: [
        Customer(id: 1, name: 'Aylin "Ay" Kaya', phone: '+90 532 000 0000', dueDate: DateTime(2026, 12, 15), createdAt: t0),
        Customer(id: 2, name: '=cmd', note: 'line1\nline2', createdAt: t0),
      ],
      entries: [
        Entry(id: 3, customerId: 1, type: EntryType.credit, amountMinor: 1250, date: t0, note: 'bread, milk', createdAt: t0),
        Entry(id: 4, customerId: 1, type: EntryType.payment, amountMinor: 500, date: t0.add(const Duration(days: 1)), createdAt: t0),
        Entry(id: 5, customerId: 2, type: EntryType.credit, amountMinor: 99, date: t0, createdAt: t0),
      ],
      settings: {SettingKeys.shopName: 'Corner Shop', SettingKeys.currencyCode: 'EUR'},
    );

void backendContract(String name, LedgerBackend Function() make) {
  group(name, () {
    test('CRUD and cascade delete', () async {
      final b = make();
      final id = await b.insertCustomer(Customer(id: 0, name: 'A', createdAt: t0));
      final eid = await b.insertEntry(Entry(id: 0, customerId: id, type: EntryType.credit, amountMinor: 100, date: t0, createdAt: t0));
      await b.updateEntry(Entry(id: eid, customerId: id, type: EntryType.payment, amountMinor: 40, date: t0, createdAt: t0));
      await b.updateCustomer(Customer(id: id, name: 'B', phone: '+1 555 0100', createdAt: t0));
      await b.saveSetting('shopName', 'X');
      await b.saveSetting('shopName', 'Y');
      var s = await b.load();
      expect(s.customers.single.name, 'B');
      expect(s.entries.single.type, EntryType.payment);
      expect(s.entries.single.amountMinor, 40);
      expect(s.settings['shopName'], 'Y');
      await b.deleteCustomer(id);
      s = await b.load();
      expect(s.customers, isEmpty);
      expect(s.entries, isEmpty);
    });

    test('replaceAll keeps ids and data', () async {
      final b = make();
      await b.insertCustomer(Customer(id: 0, name: 'old', createdAt: t0));
      await b.replaceAll(sample());
      final s = await b.load();
      expect(s.customers.map((c) => c.id).toSet(), {1, 2});
      expect(s.entries.map((e) => e.id).toSet(), {3, 4, 5});
      expect(s.settings[SettingKeys.currencyCode], 'EUR');
      expect(s.customers.firstWhere((c) => c.id == 1).dueDate, DateTime(2026, 12, 15));
      expect(s.customers.firstWhere((c) => c.id == 2).dueDate, isNull);
      final newId = await b.insertCustomer(Customer(id: 0, name: 'new', createdAt: t0));
      expect({1, 2}.contains(newId), isFalse);
    });
  });
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  backendContract('MemoryBackend', MemoryBackend.new);
  backendContract('DriftBackend', () => DriftBackend(AppDatabase(NativeDatabase.memory())));

  group('backup JSON', () {
    test('round trip', () {
      final s = decodeBackup(encodeBackup(sample()));
      expect(s.customers.first.name, 'Aylin "Ay" Kaya');
      expect(s.customers.last.note, 'line1\nline2');
      expect(s.customers.first.dueDate, DateTime(2026, 12, 15));
      expect(s.customers.last.dueDate, isNull);
      expect(s.entries.map((e) => (e.id, e.customerId, e.type, e.amountMinor, e.date)),
          sample().entries.map((e) => (e.id, e.customerId, e.type, e.amountMinor, e.date)));
      expect(s.settings, sample().settings);
    });
    test('rejects garbage, other files, future versions, orphan entries', () {
      expect(() => decodeBackup('nope'), throwsA(isA<BackupFormatException>()));
      expect(() => decodeBackup('{"a":1}'), throwsA(isA<BackupFormatException>()));
      expect(() => decodeBackup('{"kind":"borrow-backup","version":99,"customers":[],"entries":[]}'),
          throwsA(isA<BackupFormatException>()));
      expect(() => decodeBackup('{"kind":"borrow-backup","version":1,"customers":[],"entries":[{"id":1,"customerId":9,"type":"credit","amountMinor":1,"date":"2026-01-01","createdAt":"2026-01-01"}]}'),
          throwsA(isA<BackupFormatException>()));
    });
  });

  test('CSV export: quoting, newest first, formula guard', () {
    final csv = encodeCsv(sample(),
        header: 'Date,Customer,Phone,Type,Amount,Note',
        creditLabel: 'Credit', paymentLabel: 'Payment', currencyDigits: 2);
    final lines = csv.trimRight().split('\r\n');
    expect(lines.first, 'Date,Customer,Phone,Type,Amount,Note');
    expect(lines[1], "2026-12-08,\"Aylin \"\"Ay\"\" Kaya\",'+90 532 000 0000,Payment,5.00,");
    expect(csv, contains("\"Aylin \"\"Ay\"\" Kaya\",'+90 532 000 0000,Credit,12.50,\"bread, milk\""));
    expect(csv, contains(",'=cmd,,Credit,0.99,"));
  });
}
