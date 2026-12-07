| Route | Screen | States | Demo route |
|---|---|---|---|
| / | Home: summary + list + search + Add | loading/empty(first launch)/no-results/error/success | /demo/home, /demo/empty |
| /customer/:id | Customer detail: balance, Remind, history, +Credit / −Payment | loading/empty history/error/success | /demo/customer |
| /customer/new, /customer/:id/edit | Add/Edit customer | validation error/saving/success | — |
| /customer/:id/tx/new?type=, /tx/:id/edit | Add/Edit transaction (big keypad) | validation/saving/success | /demo/add-tx |
| /settings | Settings + export/backup/restore | idle/working/error/success | /demo/settings |
