import 'package:drift/drift.dart';

import '../domain/models.dart';
import 'backend.dart';
import 'database.dart';

class DriftBackend implements LedgerBackend {
  DriftBackend(this.db);

  final AppDatabase db;

  static Customer _customer(CustomerRow r) => Customer(
      id: r.id, name: r.name, phone: r.phone, note: r.note, dueDate: r.dueDate, createdAt: r.createdAt);

  static Entry _entry(EntryRow r) => Entry(
        id: r.id,
        customerId: r.customerId,
        type: EntryType.values[r.type.index],
        amountMinor: r.amountMinor,
        date: r.date,
        note: r.note,
        createdAt: r.createdAt,
      );

  static CustomersCompanion _customerRow(Customer c, {bool withId = false}) =>
      CustomersCompanion(
        id: withId ? Value(c.id) : const Value.absent(),
        name: Value(c.name),
        phone: Value(c.phone),
        note: Value(c.note),
        dueDate: Value(c.dueDate),
        createdAt: Value(c.createdAt),
      );

  static EntriesCompanion _entryRow(Entry e, {bool withId = false}) => EntriesCompanion(
        id: withId ? Value(e.id) : const Value.absent(),
        customerId: Value(e.customerId),
        type: Value(EntryTypeColumn.values[e.type.index]),
        amountMinor: Value(e.amountMinor),
        date: Value(e.date),
        note: Value(e.note),
        createdAt: Value(e.createdAt),
      );

  @override
  Future<Snapshot> load() async => Snapshot(
        customers: (await db.select(db.customers).get()).map(_customer).toList(),
        entries: (await db.select(db.entries).get()).map(_entry).toList(),
        settings: {for (final s in await db.select(db.settings).get()) s.key: s.value},
      );

  @override
  Future<int> insertCustomer(Customer c) => db.into(db.customers).insert(_customerRow(c));

  @override
  Future<void> updateCustomer(Customer c) =>
      (db.update(db.customers)..where((t) => t.id.equals(c.id))).write(_customerRow(c));

  @override
  Future<void> deleteCustomer(int id) => db.transaction(() async {
        await (db.delete(db.entries)..where((t) => t.customerId.equals(id))).go();
        await (db.delete(db.customers)..where((t) => t.id.equals(id))).go();
      });

  @override
  Future<int> insertEntry(Entry e) => db.into(db.entries).insert(_entryRow(e));

  @override
  Future<void> updateEntry(Entry e) =>
      (db.update(db.entries)..where((t) => t.id.equals(e.id))).write(_entryRow(e));

  @override
  Future<void> deleteEntry(int id) =>
      (db.delete(db.entries)..where((t) => t.id.equals(id))).go();

  @override
  Future<void> saveSetting(String key, String value) => db
      .into(db.settings)
      .insertOnConflictUpdate(SettingsCompanion(key: Value(key), value: Value(value)));

  @override
  Future<void> replaceAll(Snapshot s) => db.transaction(() async {
        await db.delete(db.entries).go();
        await db.delete(db.customers).go();
        await db.delete(db.settings).go();
        await db.batch((b) {
          b.insertAll(db.customers, s.customers.map((c) => _customerRow(c, withId: true)));
          b.insertAll(db.entries, s.entries.map((e) => _entryRow(e, withId: true)));
          b.insertAll(db.settings, [
            for (final kv in s.settings.entries)
              SettingsCompanion(key: Value(kv.key), value: Value(kv.value)),
          ]);
        });
      });
}
