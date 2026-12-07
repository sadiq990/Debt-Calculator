# Architecture
- Feature-first: `lib/core` (db, money, formatting, errors), `lib/design_system` (tokens, theme, widgets), `lib/features/{customers,transactions,reminder,summary,settings}/{data,domain,presentation}`.
- State: `ChangeNotifier` + `ListenableBuilder` (idea file forbids a large state framework — overrides factory default Riverpod; see DECISIONS).
- Routing: `go_router` (needed for DEMO_MODE direct routes on web).
- Storage: `drift` + `sqlite3_flutter_libs`; web preview uses drift's wasm/in-memory backend. Money = int minor units. Balance computed in SQL.
- l10n: `flutter_localizations` + `intl`, `lib/l10n/app_en.arb`. No hard-coded UI strings.
- Errors: one `AppError` type + `runGuarded` wrapper; UI shows inline error states.
- DEMO_MODE: `--dart-define=DEMO_MODE=true` seeds ~12 customers/~60 transactions; routes `/demo/home`, `/demo/customer`, `/demo/add-tx`, `/demo/settings`, `/demo/empty`.
- Backend: none. No network, no analytics, no accounts.
