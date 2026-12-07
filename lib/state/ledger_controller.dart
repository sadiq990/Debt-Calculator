import 'package:flutter/foundation.dart' hide Summary;
import 'package:flutter/widgets.dart';

import '../core/money.dart';
import '../data/backend.dart';
import '../domain/ledger_math.dart';
import '../domain/models.dart';

enum LoadStatus { loading, ready, error }

/// Single source of app state. Holds a full in-memory copy (a shop's ledger is
/// small) and writes through to the backend.
class LedgerController extends ChangeNotifier {
  LedgerController(this._backend, {DateTime Function()? clock, String? deviceLocale})
      : _clock = clock ?? DateTime.now,
        _deviceLocale = deviceLocale ?? PlatformDispatcher.instance.locale.toLanguageTag();

  final LedgerBackend _backend;
  final DateTime Function() _clock;
  final String _deviceLocale;

  LoadStatus status = LoadStatus.loading;
  Snapshot _data = const Snapshot();
  Map<int, int> _balances = {};

  DateTime get now => _clock();
  List<Customer> get customers => sortByDebt(_data.customers, _balances);
  int balanceFor(int customerId) => _balances[customerId] ?? 0;
  Summary get summary => summarize(_data.entries, now);
  Snapshot get snapshot => _data;

  String get shopName => _data.settings[SettingKeys.shopName] ?? '';
  String get currencyCode =>
      _data.settings[SettingKeys.currencyCode] ?? defaultCurrencyFor(_deviceLocale.replaceAll('-', '_'));
  int get digits => currencyDigits(currencyCode);
  String money(int minor) => formatMoney(minor, currencyCode);

  Customer? customer(int id) {
    for (final c in _data.customers) {
      if (c.id == id) return c;
    }
    return null;
  }

  Entry? entry(int id) {
    for (final e in _data.entries) {
      if (e.id == id) return e;
    }
    return null;
  }

  /// Newest first.
  List<Entry> entriesFor(int customerId) =>
      _data.entries.where((e) => e.customerId == customerId).toList()
        ..sort((a, b) {
          final d = b.date.compareTo(a.date);
          return d != 0 ? d : b.createdAt.compareTo(a.createdAt);
        });

  Future<void> load() async {
    status = LoadStatus.loading;
    notifyListeners();
    try {
      _set(await _backend.load());
      status = LoadStatus.ready;
    } catch (e, st) {
      debugPrint('load failed: $e\n$st');
      status = LoadStatus.error;
    }
    notifyListeners();
  }

  void _set(Snapshot s) {
    _data = s;
    _balances = balancesByCustomer(s.entries);
  }

  /// Every write reloads from the backend so UI always mirrors storage.
  Future<T> _write<T>(Future<T> Function() op) async {
    final result = await op();
    _set(await _backend.load());
    notifyListeners();
    return result;
  }

  Future<int> addCustomer({required String name, String? phone, String? note}) =>
      _write(() => _backend.insertCustomer(
          Customer(id: 0, name: name, phone: phone, note: note, createdAt: now)));

  Future<void> updateCustomer(Customer c) => _write(() => _backend.updateCustomer(c));
  Future<void> deleteCustomer(int id) => _write(() => _backend.deleteCustomer(id));

  Future<int> addEntry({
    required int customerId,
    required EntryType type,
    required int amountMinor,
    required DateTime date,
    String? note,
  }) =>
      _write(() => _backend.insertEntry(Entry(
            id: 0,
            customerId: customerId,
            type: type,
            amountMinor: amountMinor,
            date: date,
            note: note,
            createdAt: now,
          )));

  Future<void> updateEntry(Entry e) => _write(() => _backend.updateEntry(e));
  Future<void> deleteEntry(int id) => _write(() => _backend.deleteEntry(id));

  Future<void> setShopName(String v) => _write(() => _backend.saveSetting(SettingKeys.shopName, v.trim()));
  Future<void> setCurrency(String code) => _write(() => _backend.saveSetting(SettingKeys.currencyCode, code));
  Future<void> restore(Snapshot s) => _write(() => _backend.replaceAll(s));
}

class LedgerScope extends InheritedNotifier<LedgerController> {
  const LedgerScope({super.key, required LedgerController controller, required super.child})
      : super(notifier: controller);

  static LedgerController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LedgerScope>()!.notifier!;

  static LedgerController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<LedgerScope>()!.notifier!;
}
