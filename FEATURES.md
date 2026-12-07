| Feature | Planned | Implemented | Tested (how) |
|---|---|---|---|
| Customers CRUD + search + sort by debt | yes | yes | unit (sort/search), widget flow, Chrome |
| Transactions CRUD + history + balance | yes | yes | unit (balance), widget flow (≤3 taps), Chrome |
| Reminder WhatsApp/SMS/share sheet | yes | yes | unit (URL format); launching apps needs iPhone |
| Summary header | yes | yes | unit (today/debtors), Chrome |
| Settings: shop name, currency | yes | yes | Chrome |
| CSV export | yes | yes | unit (quoting, formula guard); share sheet needs iPhone |
| JSON backup/restore | yes | yes | unit (round trip, invalid files) |
| SQLite storage (drift) | yes | yes | unit (DriftBackend in-memory) |
| DEMO_MODE seed + routes | yes | yes | Chrome (DEMO_ROUTE / URL hash) |
