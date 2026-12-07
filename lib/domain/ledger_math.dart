import 'models.dart';

/// Balance = sum(credit) − sum(payment). Never stored; always derived.
int balanceOf(Iterable<Entry> entries) =>
    entries.fold(0, (sum, e) => sum + e.signedMinor);

Map<int, int> balancesByCustomer(Iterable<Entry> entries) {
  final result = <int, int>{};
  for (final e in entries) {
    result[e.customerId] = (result[e.customerId] ?? 0) + e.signedMinor;
  }
  return result;
}

class Summary {
  const Summary({
    required this.totalOwedMinor,
    required this.debtorCount,
    required this.todayCreditMinor,
    required this.todayPaymentMinor,
  });

  final int totalOwedMinor;
  final int debtorCount;
  final int todayCreditMinor;
  final int todayPaymentMinor;
}

Summary summarize(Iterable<Entry> entries, DateTime now) {
  final balances = balancesByCustomer(entries).values.where((b) => b > 0);
  var credit = 0, payment = 0;
  for (final e in entries) {
    if (e.date.year == now.year && e.date.month == now.month && e.date.day == now.day) {
      if (e.type == EntryType.credit) {
        credit += e.amountMinor;
      } else {
        payment += e.amountMinor;
      }
    }
  }
  return Summary(
    totalOwedMinor: balances.fold(0, (a, b) => a + b),
    debtorCount: balances.length,
    todayCreditMinor: credit,
    todayPaymentMinor: payment,
  );
}

/// Highest debt first, then name.
List<Customer> sortByDebt(List<Customer> customers, Map<int, int> balances) =>
    [...customers]..sort((a, b) {
        final byDebt = (balances[b.id] ?? 0).compareTo(balances[a.id] ?? 0);
        return byDebt != 0 ? byDebt : a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });

List<Customer> search(List<Customer> customers, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return customers;
  final digits = q.replaceAll(RegExp(r'\D'), '');
  return customers.where((c) {
    if (c.name.toLowerCase().contains(q)) return true;
    final phone = c.phone?.replaceAll(RegExp(r'\D'), '') ?? '';
    return digits.isNotEmpty && phone.contains(digits);
  }).toList();
}
