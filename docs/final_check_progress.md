# Final check (target v1.5.0): progress

> MySQL on this PC froze on 2026-12-31 and was rebuilt from a verified dump (same rows and checksums). Damaged folder kept: C:/xampp/mysql/data_damaged_2026-12-31; copies and dumps: D:/mysql_backup_2026-12-31.

Resume from the first section that is not DONE. Phone: Pixel 9 emulator (emulator-5554), signed out at the start.
The owner types every El Baraka password. Never type them.

Order used: 1, then the server parts of 3/4/5 (tests on forever_one_test), then the screens (2), then the phone sign-ins (4), then the release.

## 1. Clean start: DONE
- Fixed: `seed_demo.php` summary counted only `in` and `out`, so units returned by the cancelled sale were missing ("Semoule fine 5 kg: 0 left"). Now 4 left, the same as the app.
- Demo reseeded: 69 sales, 11 purchases, 17 products, To collect 1 796.69 DT, To pay 1 205.51 DT.
- tests/seed_check.php now checks that the summary equals the app's stock.

## 3. Numbers agree everywhere: DONE
New `tests/numbers_check.php`: To collect, overdue, To pay, stock value, products to reorder, and FAC/BC/AV numbering with no gaps, on Home, the lists, Insights, the report and the Copilot; before and after a sale, a part payment, a cancel and a received order. Revenue stays in `revenue_check.php`.

## 4. Roles: DONE
`roles_check.php` calls every route (checked against routes.php) as each of the six roles, and with no sign-in.
- Fixed: finance and auditor could not open the audit log although their role has it.
Phone, stock manager (Pixel 9, EN + FR): DONE. Home, notifications, menu, Stock, product, Movements (transfer refused above stock, transfer of 6, correction 32 -> 30), Purchases, Suppliers, Categories, Warehouses, Insights, Copilot, Scanner. No Sales, Customers, Users, Company or Audit log in the menu.
Fixed there: names cut in Home's Recent activity; quantities splitting onto the next line in invoices and purchases.
Phone, sales rep (Pixel 9, EN + FR): DONE. Sale above stock refused, sale of 2 (FAC-2026-0070), invoice PDF, payment above the balance refused, full payment, customers, stock, Insights with Follow-ups, Copilot, profile. No purchases, suppliers, cost, margin, stock value, movements, users, company or audit log; no Cancel or Correct.
Fixed there: **the sales rep's Stock list opened sorted by VAT** instead of lowest stock first (fixed column number, supplier column hidden for them). Test in roles_test.dart.
Phone, admin (Pixel 9, EN + FR): DONE. New sale, Correct (FAC-2026-0069 -> AV-2026-0002 -> FAC-2026-0071), credit note PDF, receive, new purchase, purchase payment, movements, report PDF, users, audit log, company, Insights, Copilot, scanner.
Fixed there:
- The cancel / Correct dialog's "Reason (required)" label was never visible (field_text_size_test.dart).
- French phone Stock list cut "41 restants" to "41" (roles_test.dart).
- A warehouse counted products it no longer holds (stock_moves_check.php).
- The audit log did not say which product a stock movement was for (stock_moves_check.php, audit_page_test.dart).
- The report's "10 most critical products" listed OK products in no order (numbers_check.php).
- **The scanner read "1 249,160" as 249.16** and cut millimes; it now reads both and prefers the total line (last_fixes_check.php).
- Copilot amounts could split over two lines (movement_note_test.dart).
- French mixed Email / E-mail and Copilot / Copilote.
Screenshots: docs/screens_check/final_phone.

## 5. Robustness: DONE
New `tests/input_check.php` (116 checks). `sh tests/run_all.sh` runs every PHP check at once, each on its own test database.
Fixed:
- **Private files could be downloaded from the web server** (.env, .git, uploads, source). New `.htaccess`: only `public/` answers.
- Sales, purchases, movements, payments, products, customers, suppliers, profile: bad values are refused with a clear message (negative, zero, decimal or huge quantity, bad price, date, e-mail, status, blank or too long name). Unknown ids and another company's ids answer 404.
- A sale or a stock-out above the warehouse's stock is refused; so is a payment above the balance.
- **Stock movement: "Transfer" and "Correction" were saved but changed no stock figure. Both now work** (owner's request):
  - Correction: the counted quantity, or + / - units, with a required reason; writes one "in" or "out" movement for the difference.
  - Transfer: one transaction, an "out" and an "in" sharing a transfer_id, each naming the other warehouse; refused above the source's stock.
  - Stock manager and admin only. Audit log: stock_transfer, stock_correction. New columns stock_movements.kind and transfer_id (database/migrate.php).
  - The form shows what the warehouse holds and the effect before saving (GET /stock/levels).
  - Tests: tests/stock_moves_check.php (51), numbers_check after both, test/final_check_forms_test.dart (phone + web, EN + FR).
- Payment form: a refused payment keeps the typed amount; a double tap sends it once.
- Scanner: only real pictures, stored under our own name (a .php upload could have been run).
- Receiving an order twice at the same moment can no longer add the stock twice.
- Inactive products no longer raise low-stock alerts; Copilot and Home use the same stock value.
- PHP and MySQL both on Tunisia's time; PHP errors never printed in an answer.
- A cancelled invoice PDF said "Paid in full"; it says "Cancelled".
Session end (expired, idle, deactivated): checked by session_renewal_test.dart, auth_interceptor_test.dart and last_fixes_check.php, not by hand on the phone.
Phone: server unreachable and wrong password give clear messages, no crash.
Checked, fine: new company sees nothing of El Baraka; audit log records logins, sales, cancels, payments, movements, purchases; Copilot with no internet answers from local data in about 6 s.

## 2. Screens: DONE
Web at 1440, 1023 and 840 px, EN and FR (tool/web_screens_test.dart), PDFs in EN and FR.
Fixed: field text sizes (typed text and hint 16, label 15, owner's request); product names cut beside the stock panel; audit details column; movement origin; summary cards of unequal height; search hints and "Partiellement payé" cut in French; "Dormants" on a single product; "unit" and "name@company.tn" shown in French; French colon spacing; cramped users table at medium width.

## Release: DONE
flutter analyze clean, 329 app tests, 8 PHP checks (506 assertions). Demo reseeded, v1.5.0+150 on the Pixel 9 and on the web, tag v1.5.0 in both repos, docs/screens_check/final_check.pdf.

## Three bugs the owner asked to fix before the release: DONE
Tests: tests/last_fixes_check.php (37), final_check_forms_test.dart, error_text_test.dart.
- Cancelling a purchase is refused (PURCHASE_STOCK_USED) when it would make a warehouse's stock negative. Seen on the phone.
- A deactivated or deleted user is refused on the next request; a changed role applies at once too.
- New sale shows the chosen warehouse's stock and follows a change of warehouse. Seen on the phone.

## Future ideas (not built)
- The admin's Copilot history holds the whole company's questions; it could name who asked each one.
