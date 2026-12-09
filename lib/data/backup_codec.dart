import 'dart:convert';

import 'package:intl/intl.dart';

import '../domain/models.dart';

/// JSON backup format. Bump [backupVersion] on breaking changes.
const backupVersion = 1;
const backupKind = 'borrow-backup';

String encodeBackup(Snapshot s) => const JsonEncoder.withIndent('  ').convert({
      'kind': backupKind,
      'version': backupVersion,
      'settings': s.settings,
      'customers': [
        for (final c in s.customers)
          {
            'id': c.id,
            'name': c.name,
            'phone': c.phone,
            'note': c.note,
            'dueDate': c.dueDate?.toIso8601String(),
            'createdAt': c.createdAt.toIso8601String(),
          },
      ],
      'entries': [
        for (final e in s.entries)
          {
            'id': e.id,
            'customerId': e.customerId,
            'type': e.type.name,
            'amountMinor': e.amountMinor,
            'date': e.date.toIso8601String(),
            'note': e.note,
            'createdAt': e.createdAt.toIso8601String(),
          },
      ],
    });

class BackupFormatException implements Exception {
  const BackupFormatException(this.reason);
  final String reason;
  @override
  String toString() => 'BackupFormatException: $reason';
}

/// Throws [BackupFormatException] on anything that is not a valid backup.
Snapshot decodeBackup(String source) {
  try {
    final json = jsonDecode(source);
    if (json is! Map || json['kind'] != backupKind) {
      throw const BackupFormatException('not a Borrow backup');
    }
    if (json['version'] is! int || (json['version'] as int) > backupVersion) {
      throw const BackupFormatException('unsupported version');
    }
    final customers = [
      for (final c in json['customers'] as List)
        Customer(
          id: c['id'] as int,
          name: c['name'] as String,
          phone: c['phone'] as String?,
          note: c['note'] as String?,
          dueDate: c['dueDate'] == null ? null : DateTime.parse(c['dueDate'] as String),
          createdAt: DateTime.parse(c['createdAt'] as String),
        ),
    ];
    final ids = customers.map((c) => c.id).toSet();
    final entries = [
      for (final e in json['entries'] as List)
        Entry(
          id: e['id'] as int,
          customerId: e['customerId'] as int,
          type: EntryType.values.byName(e['type'] as String),
          amountMinor: e['amountMinor'] as int,
          date: DateTime.parse(e['date'] as String),
          note: e['note'] as String?,
          createdAt: DateTime.parse(e['createdAt'] as String),
        ),
    ];
    if (entries.any((e) => !ids.contains(e.customerId) || e.amountMinor <= 0)) {
      throw const BackupFormatException('inconsistent entries');
    }
    return Snapshot(
      customers: customers,
      entries: entries,
      settings: (json['settings'] as Map? ?? {}).map((k, v) => MapEntry('$k', '$v')),
    );
  } on BackupFormatException {
    rethrow;
  } catch (e) {
    throw BackupFormatException('$e');
  }
}

/// One row per entry, newest first. RFC 4180 quoting. Amount in major units
/// with a dot, so Excel/Numbers read it as a number.
String encodeCsv(
  Snapshot s, {
  required String header,
  required String creditLabel,
  required String paymentLabel,
  required int currencyDigits,
}) {
  final byId = {for (final c in s.customers) c.id: c};
  final entries = [...s.entries]..sort((a, b) => b.date.compareTo(a.date));
  final date = DateFormat('yyyy-MM-dd');
  final rows = [header];
  for (final e in entries) {
    final c = byId[e.customerId];
    rows.add([
      date.format(e.date),
      c?.name ?? '',
      c?.phone ?? '',
      e.type == EntryType.credit ? creditLabel : paymentLabel,
      (e.amountMinor / _pow10(currencyDigits)).toStringAsFixed(currencyDigits),
      e.note ?? '',
    ].map(_csvCell).join(','));
  }
  return '${rows.join('\r\n')}\r\n';
}

int _pow10(int n) => n <= 0 ? 1 : 10 * _pow10(n - 1);

String _csvCell(String v) {
  // Neutralise spreadsheet formula injection.
  final safe = RegExp(r'^[=+\-@]').hasMatch(v) && double.tryParse(v) == null ? "'$v" : v;
  return RegExp(r'[",\r\n]').hasMatch(safe) ? '"${safe.replaceAll('"', '""')}"' : safe;
}
