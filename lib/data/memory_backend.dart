import '../domain/models.dart';
import 'backend.dart';

class MemoryBackend implements LedgerBackend {
  MemoryBackend([Snapshot initial = const Snapshot()]) {
    _apply(initial);
  }

  final _customers = <int, Customer>{};
  final _entries = <int, Entry>{};
  final _settings = <String, String>{};
  int _nextId = 1;

  void _apply(Snapshot s) {
    _customers
      ..clear()
      ..addEntries(s.customers.map((c) => MapEntry(c.id, c)));
    _entries
      ..clear()
      ..addEntries(s.entries.map((e) => MapEntry(e.id, e)));
    _settings
      ..clear()
      ..addAll(s.settings);
    final ids = [..._customers.keys, ..._entries.keys];
    _nextId = ids.isEmpty ? 1 : ids.reduce((a, b) => a > b ? a : b) + 1;
  }

  @override
  Future<Snapshot> load() async => Snapshot(
        customers: _customers.values.toList(),
        entries: _entries.values.toList(),
        settings: Map.of(_settings),
      );

  @override
  Future<int> insertCustomer(Customer c) async {
    final id = _nextId++;
    _customers[id] = c.copyWith(id: id);
    return id;
  }

  @override
  Future<void> updateCustomer(Customer c) async => _customers[c.id] = c;

  @override
  Future<void> deleteCustomer(int id) async {
    _customers.remove(id);
    _entries.removeWhere((_, e) => e.customerId == id);
  }

  @override
  Future<int> insertEntry(Entry e) async {
    final id = _nextId++;
    _entries[id] = e.copyWith(id: id);
    return id;
  }

  @override
  Future<void> updateEntry(Entry e) async => _entries[e.id] = e;

  @override
  Future<void> deleteEntry(int id) async => _entries.remove(id);

  @override
  Future<void> saveSetting(String key, String value) async => _settings[key] = value;

  @override
  Future<void> replaceAll(Snapshot s) async => _apply(s);
}
