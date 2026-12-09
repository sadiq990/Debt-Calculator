import '../domain/models.dart';

/// Realistic data for store screenshots (DEMO_MODE). Dates relative to [now].
Snapshot demoSnapshot(DateTime now) {
  final day = DateTime(now.year, now.month, now.day);
  DateTime ago(int days, [int hour = 10]) => day.subtract(Duration(days: days)).add(Duration(hours: hour));

  const people = [
    ('Maria Lopez', '+1 415 555 0132', 'Bakery next door'),
    ('Ahmed Hassan', '+44 7700 900481', null),
    ('Aylin Kaya', '+90 532 555 0148', 'Pays on Fridays'),
    ('Jonas Weber', '+49 1512 5550197', null),
    ('Priya Sharma', '+91 98765 50123', null),
    ('Lucas Martin', '+33 6 12 34 56 78', 'Taxi driver'),
    ('Chen Wei', null, null),
    ('Sofia Rossi', '+39 347 555 0167', null),
    ('Kwame Mensah', '+233 24 555 0190', null),
    ('Elena Petrova', '+359 88 555 0122', null),
    ('Tom Becker', '+1 646 555 0175', 'Café owner'),
    ('Nadia Rahimova', '+994 50 555 01 33', null),
  ];

  // (customerIndex, daysAgo, credit?, amountMinor, note)
  const moves = [
    (0, 40, true, 8450, 'Flour, sugar'), (0, 26, false, 5000, null), (0, 9, true, 12780, 'Weekly order'), (0, 0, true, 2340, null),
    (1, 33, true, 4200, null), (1, 12, true, 3150, 'Phone top-up'), (1, 2, false, 2000, null),
    (2, 21, true, 6400, null), (2, 14, false, 6400, null), (2, 6, true, 9875, 'Rice, oil, tea'), (2, 0, false, 1500, null),
    (3, 18, true, 2290, null),
    (4, 50, true, 15600, 'Wedding order'), (4, 35, false, 7000, null), (4, 3, true, 4430, null),
    (5, 8, true, 1890, 'Coffee, snacks'), (5, 1, false, 1890, null),
    (6, 11, true, 3560, null), (6, 0, true, 980, null),
    (7, 27, true, 7725, null), (7, 20, false, 3000, null),
    (8, 5, true, 5120, null),
    (9, 16, true, 2650, null), (9, 4, false, 2650, null),
    (10, 30, true, 21400, 'Milk crates'), (10, 15, false, 10000, null), (10, 2, true, 6300, null),
    (11, 7, true, 4780, null), (11, 0, true, 1260, 'Bread'),
  ];

  // Promised dates: Aylin in 3 days, Kwame 2 days ago (overdue).
  final due = {3: day.add(const Duration(days: 3)), 9: day.subtract(const Duration(days: 2))};
  final customers = [
    for (var i = 0; i < people.length; i++)
      Customer(
        id: i + 1,
        name: people[i].$1,
        phone: people[i].$2,
        note: people[i].$3,
        dueDate: due[i + 1],
        createdAt: ago(60),
      ),
  ];
  final entries = [
    for (var i = 0; i < moves.length; i++)
      Entry(
        id: 100 + i,
        customerId: moves[i].$1 + 1,
        type: moves[i].$3 ? EntryType.credit : EntryType.payment,
        amountMinor: moves[i].$4,
        date: ago(moves[i].$2, 9 + i % 8),
        note: moves[i].$5,
        createdAt: ago(moves[i].$2, 9 + i % 8),
      ),
  ];
  return Snapshot(
    customers: customers,
    entries: entries,
    settings: {SettingKeys.shopName: 'Corner Market', SettingKeys.currencyCode: 'USD'},
  );
}
