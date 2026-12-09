# Borrow — offline credit book for small shops

Borrow helps small shop owners keep track of customer credit: **who owes what**, in one glance, and a **one-tap reminder** when it is time to pay.
Everything stays on the device. Borrow has no server, no accounts, no analytics and no ads.

> Status: MVP feature-complete, tested locally (unit and widget tests, Chrome preview). Not yet tested on an iPhone. iOS builds will run through Codemagic → TestFlight.
> "Borrow" is a working name.

## Features (v1.0)

| | |
|---|---|
| **Customers** | Add, edit and delete customers (name, optional international phone number, note). Search by name or phone. The list is sorted by highest debt first. |
| **Transactions** | "Gave credit" (+) or "Got payment" (−) with amount, date and note. Full history per customer. Edit or delete an entry (asks to confirm). A credit takes 2 taps from the customer screen. |
| **Balance** | Credit minus payments. Always calculated, never stored. Money is kept as integer minor units (cents). |
| **Reminder** | Sends a ready-made message by WhatsApp (`wa.me`), Messages (`sms:…&body=`) or the share sheet if the customer has no phone number. |
| **Overdue** | A customer is overdue when the promised date has passed, or when there is no promised date and no payment for 30 days. The home screen has All / Overdue filters, and the customer screen shows how many days they have gone without paying. |
| **Promised date + notification** | Record the day a customer promises to pay. Borrow sends a local notification at 09:00 that day while money is still owed. Permission is asked only when the first date is set. |
| **Statement** | Share a plain-text statement with every entry, the balance and the promised date. It ends a "how much do I owe?" argument in one message. |
| **Face ID lock** | An optional lock using Face ID or the device passcode. It locks again when the app goes to the background. |
| **Summary** | Total owed to you, number of customers who owe, today's credit and payments. |
| **Settings** | Shop name (used in reminders), currency (defaults to the device locale). |
| **Export / backup** | Export as CSV for Excel or Numbers (UTF-8 BOM, formula-injection safe). Back up and restore all data as JSON through the share sheet and file picker. |

## Design — "Ink"

A modern iOS look: monochrome ink with one lime highlight, borderless surfaces with continuous (superellipse) corners, capsule buttons and frosted bottom bars. Red and green appear only in amounts and icons, never as button fills. Light and dark mode are both supported. Fonts are bundled (Bricolage Grotesque and Inter, OFL), so Chrome and iPhone look the same. Full tokens are in [DESIGN.md](DESIGN.md).

## Tech

- **Flutter / Dart**, iOS target (a web build is used only as a design preview)
- `cupertino_ui` widgets, `go_router`, `ChangeNotifier` + `InheritedNotifier` (no large state framework)
- `drift` + `drift_flutter` (SQLite) on iOS; an in-memory backend for the web preview and tests
- `intl` + ARB localization (`lib/l10n/app_en.arb`). English ships first, and adding a language only needs a new `app_xx.arb` file.
- `url_launcher`, `share_plus`, `file_picker`, `flutter_local_notifications` + `timezone`, `local_auth`

```
lib/
  core/            money + phone helpers
  data/            backend interface, drift + memory backends, JSON/CSV codec
  domain/          models, balance math, reminder URLs
  state/           LedgerController (single source of state)
  design_system/   tokens, theme, reusable widgets
  features/        home, customer detail, forms, entry keypad, settings, reminder
  demo/            seeded data for screenshots
  l10n/            ARB strings (+ generated code)
```

## Run locally

```bash
flutter pub get
dart run build_runner build     # generates drift code (lib/data/database.g.dart is committed)
flutter test                    # 31 tests: balance, summary, money, CSV, JSON backup, drift, UI flows
flutter analyze
```

Web design preview with realistic demo data:

```bash
flutter build web --dart-define=DEMO_MODE=true
# serve build/web, then open e.g. /#/customer/1 or /#/settings
```

`DEMO_MODE=true` seeds 12 customers (2 overdue, 1 with a promised date coming up) and 29 entries in memory (nothing is written to disk). `--dart-define=DEMO_ROUTE=/customer/1` opens a screen directly, which is used for store screenshots. Run without `DEMO_MODE` to see the empty first-launch state.

## Privacy

Customer names and phone numbers never leave the device. The app makes no network calls of its own. Reminders and exports go through apps the user picks (WhatsApp, Messages, the share sheet).

## Project docs

[PRD](PRD.md) · [Architecture](ARCHITECTURE.md) · [Features](FEATURES.md) · [Screen map](SCREEN_MAP.md) · [Design](DESIGN.md) · [Decisions](DECISIONS.md) · [Status](PROJECT_STATUS.md)

## License

Fonts: SIL Open Font License (see `assets/fonts/OFL-*.txt`). App code: all rights reserved unless a license file is added.
