import 'package:borrow/app.dart';
import 'package:borrow/data/memory_backend.dart';
import 'package:borrow/demo/demo_seed.dart';
import 'package:borrow/state/ledger_controller.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 7, 12);

  Future<LedgerController> pump(WidgetTester t, MemoryBackend b, {String at = '/'}) async {
    t.view.physicalSize = const Size(440, 956) * 3;
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final c = LedgerController(b, clock: () => now, deviceLocale: 'en-US');
    await c.load();
    await t.pumpWidget(BorrowApp(controller: c, initialLocation: at));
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
}
