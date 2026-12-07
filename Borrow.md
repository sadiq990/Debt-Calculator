# CLAUDE.md — Debt Book (working name, VERIFY name availability on App Store)

## Product
A simple offline ledger for small shop owners to track customer credit ("who owes me what").
Target: iOS App Store, worldwide. Language: English first. French, German, Italian come later.

## Hard constraints
- Flutter + Dart. iOS is the release target. Developer works on Windows with no Mac.
- iOS builds and TestFlight go through Codemagic (free plan). Keep build time and dependencies low.
- Everything stays local: no server, no accounts, no analytics, no ads, no network calls.
- Keep it simple. Add no features or packages beyond this file unless the developer asks.

## MVP scope (v1.0)
1. **Customers**
   - Add, edit and delete a customer: name (required), phone (optional, international format), note (optional).
   - Customer list shows each balance, sorted by highest debt first, with search by name or phone.
2. **Transactions** (per customer)
   - "Gave credit" (+) or "Got payment" (−): amount, date (default today), optional note.
   - Show the transaction history and the current balance.
   - Edit or delete a transaction (with a confirm dialog).
3. **Reminder**
   - One tap opens WhatsApp or SMS with a ready message, e.g.:
     "Hi {name}, a friendly reminder: your balance at {shopName} is {amount}. Thank you!"
   - WhatsApp: `https://wa.me/<digits>?text=<urlencoded>`. SMS: `sms:<number>&body=<urlencoded>`
     (check the iOS SMS URL format).
   - If there is no phone number, use the system share sheet instead.
4. **Summary (home header)**
   - Total owed to me, number of customers with debt, and today's credit and payments.
5. **Settings**
   - Shop name (used in the reminder text) and currency (default from device locale, user can change).
   - Export all data as CSV via the share sheet (opens in Excel/Numbers). No Excel library.
   - Backup/restore: export and import a single JSON file via the share sheet and file picker.

## Out of scope for v1.0 (later)
- Pro in-app purchase (free tier limit, e.g. 20 customers; Pro = unlimited + CSV export). Planned for v1.1.
- French, German, Italian translations (v1.1+).
- iCloud sync, multiple shops, PDF statements, dark-mode polish.

## Localization (prepare now, ship English only)
- Use `flutter_localizations` + `intl` with ARB files (`lib/l10n/app_en.arb`).
- No hard-coded user-facing strings anywhere. Every string goes through ARB from day one.
- Format money and dates with `intl` using the device locale. The currency comes from settings.
- Adding a language later should only need a new `app_xx.arb` file.

## Tech choices (check current versions on pub.dev before adding)
- State: plain `setState` / `ChangeNotifier`. No large state-management framework.
- Storage: `drift` + `sqlite3_flutter_libs` (SQLite). Store money as integer minor units (cents).
- `url_launcher` (WhatsApp/SMS), `share_plus` (CSV/JSON export), `file_picker` (import).
- iOS: add `whatsapp` and `sms` to `LSApplicationQueriesSchemes` in Info.plist if `canLaunchUrl` is used.

## Data model
- Customer: id, name, phone?, note?, createdAt
- Transaction: id, customerId, type (credit|payment), amountMinor (int), date, note?, createdAt
- Setting: key, value (shopName, currencyCode)
- Balance = sum(credit) − sum(payment). Calculate it in a query; do not store it.

## Screens
1. Home: summary header + customer list + search + "Add customer" button
2. Customer detail: balance, Remind button, history, "+ Credit" and "− Payment" buttons
3. Add/Edit customer
4. Add/Edit transaction (big numeric input, fast entry)
5. Settings

## UX rules
- Minimal taps: adding a transaction should take 3 taps or fewer from the customer screen.
- Large touch targets, readable numbers, clear red (owes) and green (settled) colors.
- Show an empty state on first launch that explains what to do.

## Testing (no Mac)
- Run and test the UI locally on Windows desktop or an Android emulator.
- Write unit tests for balance math, CSV export and JSON backup/restore.
- Test on a real iPhone via Codemagic → TestFlight.
- Never claim something was built or tested unless it actually ran.

## App Store notes (VERIFY all before submission)
- Privacy label: likely "Data Not Collected" (no server, no analytics). VERIFY against the final package list.
- Customer names and phones stay only on the user's device. Add a short privacy policy page that says this.
- Category: likely Business or Finance. VERIFY which fits better.