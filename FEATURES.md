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
| Overdue aging (promised date passed / 30 quiet days) + filter | yes | yes | unit (aging rules), widget (filter), Chrome |
| Customer statement (share text) | yes | yes | unit (format); share sheet needs iPhone |
| Promised due date (DB v2 migration, backup) | yes | yes | unit (v1→v2 migration, backends, backup), Chrome |
| Due-date notifications 09:00 | yes | yes | unit (planner); delivery needs iPhone |
| Face ID / passcode app lock | yes | yes | widget (lock gate with fake auth); Face ID needs iPhone |
