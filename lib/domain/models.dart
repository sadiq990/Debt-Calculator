enum EntryType { credit, payment }

class Customer {
  const Customer({
    required this.id,
    required this.name,
    this.phone,
    this.note,
    this.dueDate,
    required this.createdAt,
  });

  final int id;
  final String name;
  final String? phone;
  final String? note;

  /// Date the customer promised to pay (date only), or null.
  final DateTime? dueDate;
  final DateTime createdAt;

  Customer copyWith({int? id, String? name, String? phone, String? note}) =>
      Customer(
        id: id ?? this.id,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        note: note ?? this.note,
        dueDate: dueDate,
        createdAt: createdAt,
      );

  /// Sets optional fields, including back to null.
  Customer withOptional({required String? phone, required String? note, required DateTime? dueDate}) =>
      Customer(id: id, name: name, phone: phone, note: note, dueDate: dueDate, createdAt: createdAt);
}

class Entry {
  const Entry({
    required this.id,
    required this.customerId,
    required this.type,
    required this.amountMinor,
    required this.date,
    this.note,
    required this.createdAt,
  });

  final int id;
  final int customerId;
  final EntryType type;

  /// Always positive; [type] gives the sign.
  final int amountMinor;
  final DateTime date;
  final String? note;
  final DateTime createdAt;

  int get signedMinor => type == EntryType.credit ? amountMinor : -amountMinor;

  Entry copyWith({int? id, EntryType? type, int? amountMinor, DateTime? date, String? note}) =>
      Entry(
        id: id ?? this.id,
        customerId: customerId,
        type: type ?? this.type,
        amountMinor: amountMinor ?? this.amountMinor,
        date: date ?? this.date,
        note: note ?? this.note,
        createdAt: createdAt,
      );
}

/// Everything the app stores. Used for load, backup and restore.
class Snapshot {
  const Snapshot({
    this.customers = const [],
    this.entries = const [],
    this.settings = const {},
  });

  final List<Customer> customers;
  final List<Entry> entries;
  final Map<String, String> settings;
}

abstract final class SettingKeys {
  static const shopName = 'shopName';
  static const currencyCode = 'currencyCode';
  static const appLock = 'appLock';
}
