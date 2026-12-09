import 'models.dart';

/// Local time of day for "promised to pay today" notifications.
const reminderHour = 9;

class DueReminder {
  const DueReminder({required this.id, required this.at, required this.title, required this.body});

  /// Customer id (one pending reminder per customer).
  final int id;
  final DateTime at;
  final String title;
  final String body;
}

/// One reminder at 09:00 on the promised date, only for customers who still
/// owe money and only if that moment is still in the future.
List<DueReminder> planDueReminders({
  required Iterable<Customer> customers,
  required int Function(int customerId) balanceOf,
  required DateTime now,
  required String Function(Customer c) title,
  required String Function(Customer c, int balanceMinor) body,
}) {
  final result = <DueReminder>[];
  for (final c in customers) {
    final due = c.dueDate;
    final balance = balanceOf(c.id);
    if (due == null || balance <= 0) continue;
    final at = DateTime(due.year, due.month, due.day, reminderHour);
    if (!at.isAfter(now)) continue;
    result.add(DueReminder(id: c.id, at: at, title: title(c), body: body(c, balance)));
  }
  return result;
}
