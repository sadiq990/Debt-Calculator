import 'package:borrow/data/database.dart';
import 'package:borrow/data/drift_backend.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// A v1 database (before dueDate) must upgrade without losing data.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('schema v1 → v2 keeps customers and adds dueDate', () async {
    final db = AppDatabase(NativeDatabase.memory(setup: (raw) {
      raw.execute('CREATE TABLE customers (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, '
          'phone TEXT NULL, note TEXT NULL, created_at INTEGER NOT NULL)');
      raw.execute('CREATE TABLE entries (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, customer_id INTEGER NOT NULL '
          'REFERENCES customers (id) ON DELETE CASCADE, type INTEGER NOT NULL, amount_minor INTEGER NOT NULL, '
          'date INTEGER NOT NULL, note TEXT NULL, created_at INTEGER NOT NULL)');
      raw.execute('CREATE TABLE settings ("key" TEXT NOT NULL, value TEXT NOT NULL, PRIMARY KEY ("key"))');
      raw.execute("INSERT INTO customers (name, phone, created_at) VALUES ('Old Customer', '+1 555 0100', 1700000000)");
      raw.execute('PRAGMA user_version = 1');
    }));
    final backend = DriftBackend(db);

    var s = await backend.load();
    expect(s.customers.single.name, 'Old Customer');
    expect(s.customers.single.dueDate, isNull);

    final c = s.customers.single;
    await backend.updateCustomer(c.withOptional(phone: c.phone, note: null, dueDate: DateTime(2027, 1, 5)));
    s = await backend.load();
    expect(s.customers.single.dueDate, DateTime(2027, 1, 5));
    await db.close();
  });
}
