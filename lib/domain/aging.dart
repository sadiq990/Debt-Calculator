import 'ledger_math.dart';
import 'models.dart';

/// A customer with no payment for this many days is overdue (when no promised date is set).
const quietDaysLimit = 30;

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// When the current debt started to "wait": the last payment if there was
/// one, otherwise the first credit. Null when nothing is owed.
DateTime? debtSince(Iterable<Entry> entries) {
  if (balanceOf(entries) <= 0) return null;
  DateTime? lastPayment, firstCredit;
  for (final e in entries) {
    if (e.type == EntryType.payment) {
      if (lastPayment == null || e.date.isAfter(lastPayment)) lastPayment = e.date;
    } else if (firstCredit == null || e.date.isBefore(firstCredit)) {
      firstCredit = e.date;
    }
  }
  final since = lastPayment ?? firstCredit;
  return since == null ? null : _day(since);
}

class DebtStatus {
  const DebtStatus({required this.overdue, this.quietDays, this.dueDate});

  final bool overdue;

  /// Days since [debtSince]; null when nothing is owed.
  final int? quietDays;
  final DateTime? dueDate;
}

/// Overdue = something is owed AND (promised date has passed, or no promised
/// date and no payment for [quietDaysLimit] days).
DebtStatus debtStatus({required Iterable<Entry> entries, required DateTime? dueDate, required DateTime now}) {
  final since = debtSince(entries);
  if (since == null) return DebtStatus(overdue: false, dueDate: dueDate);
  final today = _day(now);
  final quiet = today.difference(since).inDays;
  final overdue = dueDate != null ? _day(dueDate).isBefore(today) : quiet >= quietDaysLimit;
  return DebtStatus(overdue: overdue, quietDays: quiet, dueDate: dueDate);
}
