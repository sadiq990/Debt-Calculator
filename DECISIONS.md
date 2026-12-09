| Date | Decision | Why | Alternatives |
|---|---|---|---|
| 2026-12-07 | Placeholder bundle ID com.example.borrow | Owner has none yet; local testing only | Wait (blocks work) |
| 2026-12-07 | ChangeNotifier instead of Riverpod | Idea file explicitly forbids large state frameworks | Riverpod (factory default) |
| 2026-12-07 | go_router kept | Needed for DEMO_MODE direct routes | Navigator 1.0 |
| 2026-12-07 | Local preview = Chrome (web); idea's Windows/Android testing not used | Factory rule: Chrome 440x956; no Android setup | Windows desktop |
| 2026-12-07 | Balance computed in Dart from loaded entries, not SQL | Same logic for SQLite and web memory backend; still never stored | SQL SUM query |
| 2026-12-07 | Web preview uses in-memory backend | drift on web needs downloaded sqlite3.wasm; web is preview only | Download wasm |
| 2026-12-07 | drift_flutter instead of sqlite3_flutter_libs | sqlite3_flutter_libs is end-of-life (0.6.0+eol) | — |
| 2026-12-07 | CSV cells starting with = + - @ get a ' prefix (incl. +phones) | Prevents spreadsheet formula injection | Raw values |
| 2026-12-07 | No LSApplicationQueriesSchemes | We call launchUrl directly, not canLaunchUrl | — |
| 2026-12-07 | Fonts: static Inter 400/500/600 + Bricolage Grotesque 600/700 from Google Fonts (OFL), licenses registered | Owner approved download; static files avoid variable-font weight issues | Variable TTFs |
| 2026-12-07 | Redesign v2 "Ink": monochrome + lime, superellipse surfaces, capsules, glass bars | Owner: v1 looked dated | Keep paper/navy |
| 2026-12-07 | Explicit Back on detail/settings: pop, else go('/') | Deep links (DEMO_ROUTE / URL) had no back route; user got stuck | Rely on implied back only |
| 2026-12-07 | Buttons: one ink primary (Credit, Save) + tinted secondary (Payment, green icon); no red/green fills | Red fill reads as destructive on iOS; colour kept for amounts/icons | Red/green filled capsules |
| 2026-12-09 | Overdue = owes AND (promised date passed, else no payment for 30 days) | Simple rule a shop owner understands | Configurable threshold |
| 2026-12-09 | Notifications: one at 09:00 local on promised date; schedule via absolute UTC instant (no flutter_timezone) | Fewer packages; DST shift at most 1h | flutter_timezone |
| 2026-12-09 | Ask notification permission only when a due date is first set | HIG: ask in context | Ask at launch |
| 2026-12-09 | App lock relocks only on `paused`, falls back to passcode | Face ID sheet makes app inactive (no loop); owner never locked out | Biometric-only |
| 2026-12-09 | Backup format stays v1 (dueDate optional field) | Additive; old backups still restore | Bump to v2 |
