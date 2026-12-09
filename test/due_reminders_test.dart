import 'package:borrow/domain/due_reminders.dart';
import 'package:borrow/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final created = DateTime(2026);
  Customer c(int id, DateTime? due) => Customer(id: id, name: 'C$id', dueDate: due, createdAt: created);

  test('only owing customers with a future 09:00 on the promised date', () {
    final now = DateTime(2026, 12, 9, 10); // after 09:00 today
    final plan = planDueReminders(
      customers: [
        c(1, DateTime(2026, 12, 15)), // owes, future → yes
        c(2, DateTime(2026, 12, 15)), // settled → no
        c(3, null), // no date → no
        c(4, DateTime(2026, 12, 9)), // today but 09:00 already passed → no
        c(5, DateTime(2026, 12, 1)), // past → no
      ],
      balanceOf: (id) => id == 2 ? 0 : 500,
      now: now,
      title: (c) => '${c.name} promised to pay today',
      body: (c, b) => 'Balance $b',
    );
    expect(plan.map((r) => r.id), [1]);
    expect(plan.single.at, DateTime(2026, 12, 15, 9));
    expect(plan.single.title, 'C1 promised to pay today');
    expect(plan.single.body, 'Balance 500');
  });

  test('due today before 09:00 still fires today', () {
    final plan = planDueReminders(
      customers: [c(1, DateTime(2026, 12, 9))],
      balanceOf: (_) => 1,
      now: DateTime(2026, 12, 9, 7),
      title: (_) => 't',
      body: (_, _) => 'b',
    );
    expect(plan.single.at, DateTime(2026, 12, 9, 9));
  });
}
