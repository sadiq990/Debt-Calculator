import 'package:borrow/app.dart';
import 'package:borrow/data/memory_backend.dart';
import 'package:borrow/demo/demo_seed.dart';
import 'package:borrow/domain/models.dart';
import 'package:borrow/platform/app_lock.dart';
import 'package:borrow/state/ledger_controller.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 7, 12);

  Future<LedgerController> pump(WidgetTester t, MemoryBackend b, {String at = '/', Authenticator auth = const NoAuthenticator()}) async {
    t.view.physicalSize = const Size(440, 956) * 3;
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final c = LedgerController(b, clock: () => now, deviceLocale: 'en-US');
    await c.load();
    await t.pumpWidget(BorrowApp(controller: c, initialLocation: at, authenticator: auth));
    await t.pumpAndSettle();
    return c;
  }

  testWidgets('first launch: empty state → add customer → credit in ≤3 taps', (t) async {
    final c = await pump(t, MemoryBackend());
    expect(find.text('Your credit book is empty'), findsOneWidget);

    await t.tap(find.text('Add customer'));
    await t.pumpAndSettle();
    await t.tap(find.text('Save').last); // empty name → validation
    await t.pump();
    expect(find.text('Enter a name.'), findsOneWidget);
    await t.enterText(find.byType(CupertinoTextField).first, 'Aylin Kaya');
    await t.tap(find.text('Save').last);
    await t.pumpAndSettle();

    // Customer detail: tap 1 = Credit, keypad 1-2-.-5, tap 2 = Save.
    expect(find.text('No entries yet. Tap Credit when they take goods, Payment when they pay.'), findsOneWidget);
    await t.tap(find.text('Credit'));
    await t.pumpAndSettle();
    for (final k in ['1', '2', '.', '5']) {
      await t.tap(find.text(k));
    }
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();

    expect(c.balanceFor(c.customers.single.id), 1250);
    expect(find.text(r'$12.50'), findsWidgets);
    expect(find.text('Owes'), findsOneWidget);
  });

  testWidgets('demo data: home sorted by debt, summary and search', (t) async {
    final c = await pump(t, MemoryBackend(demoSnapshot(now)));
    expect(c.customers.first.name, 'Maria Lopez'); // highest balance in seed: 185.70
    expect(find.text('Owed to you'), findsOneWidget);
    await t.enterText(find.byType(CupertinoTextField), 'zzz');
    await t.pumpAndSettle();
    expect(find.text('No matches'), findsOneWidget);
  });

  testWidgets('back works from a directly opened customer and after push', (t) async {
    await pump(t, MemoryBackend(demoSnapshot(now)), at: '/customer/1');
    expect(find.text('Owed to you'), findsNothing);
    await t.tap(find.bySemanticsLabel('Back'));
    await t.pumpAndSettle();
    expect(find.text('Owed to you'), findsOneWidget);

    await t.tap(find.text('Maria Lopez'));
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('Back'));
    await t.pumpAndSettle();
    expect(find.text('Owed to you'), findsOneWidget);
  });

  testWidgets('overdue filter: promised date passed or 30 quiet days', (t) async {
    final c = await pump(t, MemoryBackend(demoSnapshot(now)));
    expect(c.overdueCustomers.map((x) => x.name), ['Priya Sharma', 'Kwame Mensah']);
    await t.tap(find.text('Overdue').first);
    await t.pumpAndSettle();
    expect(find.text('Priya Sharma'), findsOneWidget);
    expect(find.text('Maria Lopez'), findsNothing);
    await t.tap(find.text('All'));
    await t.pumpAndSettle();
    expect(find.text('Maria Lopez'), findsOneWidget);
  });

  testWidgets('app lock: locked until authentication succeeds', (t) async {
    final auth = _FakeAuth();
    final seeded = demoSnapshot(now);
    await pump(
      t,
      MemoryBackend(Snapshot(customers: seeded.customers, entries: seeded.entries, settings: {...seeded.settings, SettingKeys.appLock: 'true'})),
      auth: auth,
    );
    expect(find.text('Borrow is locked'), findsOneWidget);
    expect(find.text('Owed to you'), findsNothing);
    expect(auth.calls, greaterThanOrEqualTo(1)); // prompted automatically

    auth.result = true;
    await t.tap(find.text('Unlock'));
    await t.pumpAndSettle();
    expect(find.text('Borrow is locked'), findsNothing);
    expect(find.text('Owed to you'), findsOneWidget);
  });
}

class _FakeAuth implements Authenticator {
  bool result = false;
  int calls = 0;
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<bool> authenticate(String reason) async {
    calls++;
    return result;
  }
}
