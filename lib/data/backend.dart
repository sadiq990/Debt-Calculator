import '../domain/models.dart';

/// Persistence boundary. Drift (SQLite) on iOS; in-memory for web preview + tests.
abstract interface class LedgerBackend {
  Future<Snapshot> load();
  Future<int> insertCustomer(Customer c);
  Future<void> updateCustomer(Customer c);

  /// Also deletes the customer's entries.
  Future<void> deleteCustomer(int id);
  Future<int> insertEntry(Entry e);
  Future<void> updateEntry(Entry e);
  Future<void> deleteEntry(int id);
  Future<void> saveSetting(String key, String value);

  /// Atomically replaces all data (restore from backup).
  Future<void> replaceAll(Snapshot s);
}
