# Forever One: handover

## Versions
| Repo | Path | Latest tag | Branch |
|---|---|---|---|
| Flutter app | `D:\foreverone` | `v1.5.1` | `main` |
| PHP backend | `C:\xampp\htdocs\forever-one-backend` | `v1.5.1` | `main` |

Earlier tags: v1.0 (redesign + READMEs), v1.1 (role checks), v1.1.1 (sales rep can read the warehouse list), v1.1.2 (test database, follow-up score, seed counters).

v1.2: sales and purchases are cancelled, never deleted. Revenue is shown excl. VAT. Follow-up cards show what is owed and what is overdue.

v1.3: confirmed sales and received purchases are locked (only their notes change). Admin and finance fix them with **Correct** (cancel, then a new document pre-filled with the same lines). A cancelled sale has a printable credit note (PDF).

v1.4: an invoice PDF for every issued sale (open, download, share from the sale, phone and web). New sales carry the timbre fiscal (1.000 DT). The seller's details (address, phone, matricule fiscal, RC) are in Settings > Company (admin only) and head both the invoice and the credit note. `seed_demo.php` no longer prints the demo password.

v1.4.1: leaving a phone form with changes asks first (× / ←, Android Back and the back gesture), with "Discard this sale?" on New sale. The timbre fiscal is a switch on New sale (phone and web): on for company customers, off for individuals, and the user can change it. Each sale stores 1.000 or 0.

v1.4.2: Stock movement asks "Discard this movement?" from everywhere: as the stock manager's bottom-bar tab, as a menu page, and when switching bottom-bar tabs, opening a menu item or pressing Back with unsaved changes. App only (the backend tag points at the v1.4.1 code).

v1.4.3: the Purchases card **Awaiting delivery** counts every order not received yet, late ones included ("2", or "2 · 1 late" in red; FR "En attente de livraison", "2 · 1 en retard"), phone and web. The filter chips are unchanged. `seed_demo.php` is deterministic: the same data on every run, dates still ending today (`tests/seed_check.php` proves it).

v1.4.4: no calendar-month comparison anywhere. Home, the Copilot (the AI context, its rules and the built-in answer) and the director report all compare the last 30 days with the 30 days before, labelled that way, and give the same revenue and % change (`tests/revenue_check.php` checks it as if today were 3 March).

v1.4.5: device check as the sales rep on the Pixel 9 passed (screenshots in `docs/screens_check/v1_4_4_sales_rep/`). One server bug fixed: `manage_payments` let the sales rep read a purchase's balance and record a supplier payment through the API (the app never showed it). A payment, or a balance, now also needs `view_sales` or `view_purchases` for the document it is on. Admin and finance are unchanged; the stock manager was already blocked. Backend only (the app tag points at the v1.4.4 code plus this handover).

v1.5.0: final full check of every screen (phone and web, EN and FR), every number, all six roles and bad input. Everything found and fixed is in `docs/final_check_progress.md`; screenshots and the table are in `docs/screens_check/final_check.pdf` (local, gitignored). Main changes:
- **Stock movements: Transfer and Correction work** (before, they were saved but changed no stock). Transfer: one transaction, an "out" and an "in" sharing a `transfer_id`, refused above the source's stock. Correction: the counted quantity or +/- units, reason required, one visible "in" or "out". Stock manager and admin only. New columns `stock_movements.kind` and `transfer_id`: **run `php database/migrate.php` on any existing database.**
- Cancelling a purchase is refused (`PURCHASE_STOCK_USED`) if it would make a warehouse's stock negative.
- The user is read from the database on every request: a deactivated or deleted user is refused at once, and a changed role applies at once.
- New sale shows the chosen warehouse's stock (`GET /stock/warehouse`).
- `.htaccess` lets only `public/` answer: `.env`, `.git`, uploads and source were downloadable before. **Keep both `.htaccess` files when deploying.**
- Bad input gets a clear error (`src/Core/Input.php`, `InputError.php`); unknown or other companies' ids answer 404.
- The scanner reads millimes and thousands ("1 249,160") and prefers the total line.

v1.5.1: four points from the review of the v1.5.0 screenshots, plus one retaken screenshot.
- **Home alert banner:** the phone banner left out late deliveries (and credit limit, supplier bills, expected deliveries), so its parts did not add up to the total. Phone and web now build the same list (`_alertParts` in `dashboard_page.dart`): one part per kind, and they add up. An overdue alert is one customer, so the phone says "3 overdue customers" like the web, not "payments". The text wraps and is never cut.
- **Insights > Stock:** phone cards and web table share one order (`_priority` in `insights_page.dart`): out of stock, then low stock or reorder soon, then the rest, each with the shortest coverage first. The web did not sort ties by coverage.
- **Stock value:** one calculation, `src/Services/StockValue.php` (backend), added up by the database in exact decimals. Home, Stock page (new `stock_value` on each product, hidden from roles without `manage_products`), Warehouses, the PDF report (new line under "Stock and forecasts", same roles) and the Copilot (live and offline) all use it. On the demo data: 4 884.90 + 38.00 = 4 922.90 DT.
- **Copilot low stock:** it was already right. The v1.5.0 phone screenshots of the Copilot and Insights were taken after a test had received the late order, before the reseed, so nothing was low at that moment. `tests/numbers_check.php` now checks that it names the same products as Home, EN and FR. Take phone screenshots after the reseed.
- The Copilot writes quantities as whole numbers (it sometimes said "30.00 units").
- `tests/roles_check.php` failed now and then: it picked a random product and could take a low-stock one, which its own sales then used up. It now takes one with more than 20 units.
- Tests: `test/review_fixes_test.dart` (app), `tests/numbers_check.php` and `tests/roles_check.php` (backend).

## Rules that hold everywhere
- **Cancel, don't delete.** A cancelled sale keeps its FAC number and gets an AV-YYYY-NNNN credit note. Stock returns through a visible `return` movement and movements are never removed. A reason is required and goes into the audit log. A document with payments cannot be cancelled. A cancelled purchase keeps its BC number and its stock goes back out; it is refused if those goods were already sold or moved.
- Cancelled documents do not count in revenue, To collect, overdue, follow-ups, alerts, notifications or the Copilot.
- **Revenue is excl. VAT** (FR: CA HT). Invoiced, To collect and payables stay incl. VAT (FR: TTC).
- **Revenue is compared over rolling 30 days, never a calendar month** (on the 3rd, month-to-date against last month reads about −86% on the demo). One helper, `RevenueComparison::compute()`, gives the last 30 days (today and the 29 days before) and the 30 days before those, in whole days like Home's 30-day chart, plus the counts and the % change. The dashboard KPIs (`revenue_last_30_days`, `revenue_previous_30_days`, `revenue_growth_percent`, `sales_count_last_30_days`, which replace the `*_this_month` keys), the Copilot context and its rule 7 ("start a summary with the last 30 days"), the Copilot's built-in answer ("Last 30 days … Previous 30 days …, so +8.5%") and the director report's first card ("Revenue excl. VAT · last 30 days", "+8.5% vs previous 30 days (…)") all use it. Home itself sums its 30-day chart and its dashed line, which cover the same days. The % always prints as Home does: one decimal, "+8.5%", in both languages (`RevenueComparison::formatGrowth`). The report's card used to show all-time revenue. Dates for these windows come from `App\Core\Clock`, the real time unless a test script calls `Clock::set()`.
- **A confirmed sale is locked.** Lines, quantities, prices, customer, warehouse and dates can't change, through the API (`POST /sales/update` answers 409 `SALE_LOCKED`) or the app (no Edit button anywhere, phone or web). Only the notes change (`POST /sales/notes`). Only drafts are editable, and the app never creates drafts today.
- **Correct** (admin and finance, `cancel_sales`): asks for the reason, cancels the sale (credit note, stock back), then opens New sale pre-filled with the same customer, warehouse and lines, with a note "Corrects FAC-…". Confirming gives the next FAC number. If the user leaves New sale without confirming, the old sale stays cancelled with no replacement, so leaving asks first ("Discard this sale?", saying the cancelled invoice stays without a replacement), on the phone and the web. Hidden on a sale with payments, which can't be cancelled.
- **Received purchases follow the same rule:** `POST /purchases/update` answers 409 `PURCHASE_LOCKED` once received, notes via `POST /purchases/notes`, and Correct for admin and finance (`cancel_purchases`). A purchase still waiting for delivery moved no stock and stays editable.
- **Invoice PDF:** `GET /sales/invoice?id=…&lang=fr|en` (`view_sales`) on any issued sale (409 `NOT_ISSUED` on a draft). It shows the seller (name, address, phone, matricule fiscal, RC), the customer (name, address, matricule fiscal only when `customer_type` is `company`), FAC number, invoice and due dates, the lines (product, qty, unit price excl. VAT, VAT rate, amount excl. VAT), total excl. VAT, VAT per rate, timbre fiscal, total incl. VAT, amount paid and balance. A cancelled invoice still prints, with a red "cancelled by credit note AV-…" banner and no balance (`InvoiceService`).
- **Credit note PDF:** `GET /sales/credit-note?id=…&lang=fr|en` (`view_sales`) on a cancelled sale. It shows the AV number, the original FAC number and date, the customer, the reason, who cancelled it, the lines and the credited amounts excl. VAT, VAT, timbre fiscal and incl. VAT (`CreditNoteService`).
- Both PDFs extend `DocumentPdf` (seller header, director-report style, dompdf, Inter) and follow the app's language. In the app, the sale's **Documents** section lists the invoice (and the credit note once cancelled), each with **Open** (system PDF viewer / new browser tab), **Download** (system Save picker on Android, browser download on web) and **Share** (Android share sheet: WhatsApp, Gmail, Drive…; Web Share where the browser has it, else a download). Phones show it under the buttons, the web after the panel's buttons. The row menu has "Invoice (PDF)" and, on a cancelled sale, "Credit note (PDF)".
- **Timbre fiscal:** `sales.stamp_duty` (`decimal(10,3)`) is 1.000 DT or 0 on each sale, already inside `sales.total`. So it is in Invoiced, To collect, overdue, the sale balance, payments, follow-ups and the Copilot's receivables, and never in revenue excl. VAT (`subtotal_ht`). `POST /sales` takes `stamp_duty` (true/false or 1/0). Left out, the customer's type decides: `company` gets 1.000, `individual` gets 0 (`SaleRepository::stampDutyFor`). New sale (phone and web) has a **Stamp duty (timbre fiscal)** switch under Reference, on by default for a company customer and off for an individual. Choosing another customer goes back to that customer's default, and the app always sends the switch's value. Correct carries the cancelled sale's choice over. The totals show the timbre line only when the switch is on (and once there is a product). The invoice PDF and the credit note print the timbre line only when the sale carries it, and cancelling credits the whole total. Sales created before v1.4 keep 0.
- **Company (seller):** `tenants.address`, `phone`, `tax_id` (matricule fiscal), `trade_register` (RC). `GET`/`POST /company`, permission `manage_company` (admin only, like `manage_users`). App: Administration > Company (drawer, web sidebar, phone More).
- Invoice, credit note and purchase numbers have no gaps.
- A new sale stores and returns its totals rounded to 2 decimals (the columns are `decimal(10,2)`), so the "Sale FAC-… created" message and the list show the same amount.
- The Follow-ups score only sorts. The cards show the owed and overdue amounts.
- **Leaving a form with changes asks first.** Each form tracks its changes with the `UnsavedChanges` mixin (`formValues`, `markClean`) and wraps its page in `guardLeave`. The × / ← in the top bar (`AppDetailTopBar` now uses `maybePop`), Android Back and the back gesture then ask "Discard this sale?" (New sale, Correct), "Discard this purchase?", "Discard this payment?", "Discard this movement?" or "Discard your changes?" (customer, supplier, product, category, warehouse, user, profile, company), with **Keep editing** / **Discard**. Nothing changed: no question. Saving leaves without asking. The web sidebar asks the same question (`UnsavedChanges.confirmLeaveAny`). Stock movement is also a section of its own (the stock manager's bottom-bar tab, a menu page for others), with nothing to pop: there the shell asks through `confirmLeaveAny` before a bottom-bar tab switch (`AppTabsScaffold`), a menu item or the profile in the drawer (`AppNavList`), Back going home (`AppShell`) and the top bar's ← going to its parent. On Discard, `discardChanges()` empties the form, since the bottom-bar tab keeps its page in memory and would otherwise come back with the old values.
- Owner UI requests apply to both phone and web.
- **Purchases summary cards:** Purchased (not cancelled), Amount owed, and **Awaiting delivery**: every purchase still `draft` (ordered, not received), whether its expected date has passed or not. When some are late the card reads "N · M late" in red; tapping it opens the Late delivery chip when all are late, else Pending delivery.

## What each role can do
The backend (`src/Core/Permissions.php`) decides. The app hides what a role can't use (`ref.can('perm')`).

| Role | Can |
|---|---|
| **admin** | Everything, including users, the company details (Settings > Company), cancelling sales and purchases. |
| **finance** | Dashboard, reports, audit, customers and suppliers (read and edit), sales (create, notes, **cancel, Correct**), purchases (create, notes, **cancel, Correct**), payments, products and warehouses (read, including stock per warehouse), Copilot, insights. |
| **stock** (stock manager) | Dashboard, products, warehouses (create, edit, stock per warehouse), stock movements, suppliers (read), purchases (create, edit while pending, notes, not cancel or Correct), document scan, Copilot, insights. No customers, sales, payments or revenue. |
| **commercial** (sales rep) | Dashboard, customers (read and edit), sales (create, notes, not cancel or Correct), customer payments only (never a supplier's), products and stock (read), warehouse names only (for New sale), Copilot, insights. No suppliers, purchases, stock value or per-warehouse stock. |
| **employee** | Read-only: dashboard, products, stock, customers, sales. Can scan documents. |
| **auditor** | Read-only on almost everything, plus audit log and reports. Changes nothing. |

## Run the tests
Tests never touch the demo database. They build their own `forever_one_test` database (schema, then migrate, then seed) and refuse to run on a database whose name doesn't end in `_test`. MySQL (XAMPP) must be running.

```bash
# Backend: every check at once, each on its own test database (forever_one_test, _test_2...)
cd C:\xampp\htdocs\forever-one-backend
sh tests/run_all.sh
# One check alone: TEST_SLOT=2 php tests/<name>.php
#   roles_check       every route as each of the six roles; cancel, Correct, PDFs, timbre fiscal, numbering
#   input_check       bad input, other companies' ids, uploads
#   numbers_check     To collect, overdue, To pay, stock agree on Home, lists, Insights, report, Copilot
#   stock_moves_check transfers, corrections, warehouse counts
#   last_fixes_check  purchase cancel, deactivated users, warehouse stock, scanned totals
#   revenue_check, follow_ups_check, seed_check

# App
cd D:\foreverone
flutter analyze
flutter test -j 5                # 336 tests
git checkout macos/Flutter/GeneratedPluginRegistrant.swift   # flutter modifies it
```

## Reseed the demo
```bash
cd C:\xampp\htdocs\forever-one-backend
php database/migrate.php     # idempotent, brings the schema up to date
php database/seed_demo.php   # resets the demo data and counters
```
It creates the company "Épicerie El Baraka" (with its address, phone, matricule fiscal and RC), 69 sales (FAC-2026-0001 to 0069; the 57 to companies carry the 1.000 DT timbre fiscal in their total and payments, the 12 to individuals (Mongi Sassi, Leïla Kacem) carry none; one sale is cancelled with credit note AV-2026-0001), 11 purchases (one from SOTUPRODIS ordered 9 days ago, expected 6 days ago and not received: late), the purchases and the demo users (`admin@`, `stock@`, `ventes@elbaraka.tn`). The demo password is `DEMO_PASSWORD` in `database/seed_demo.php`. Do not copy it into docs or commits. The script never prints it (safe to run while recording the screen).

**Same data every run.** The random generator has a fixed seed (`mt_srand(20261111)`), and the story is written in "days ago" only: it never reads the real weekday, hour or day of the month, because any of those changes how many random numbers are drawn and shifts everything after it (that is why Semoule's rate used to change between runs). The shop is closed every 7th day counted back from today (3, 10, 17… days ago), and today always has two sales, 95 and 40 minutes before the seed runs. All dates end today. The "this month vs last month" tuning was removed (it depended on the day of the month); since v1.4.4 nothing compares calendar months anyway. Only ids (UUIDs), password hashes and today's two sale times differ between runs. `SEED_NOW="YYYY-MM-DD HH:MM"` seeds as if it were that moment (used by `tests/seed_check.php`).

## Build and install
- Phone (Pixel 9 emulator): `flutter build apk --release`, then `adb -s emulator-5554 install -r build/app/outputs/flutter-apk/app-release.apk`. This leaves no background `flutter run` behind. `flutter run -d emulator-5554 --release` also works (about 4 minutes).
- Web: `cd D:/foreverone && MSYS_NO_PATHCONV=1 flutter build web --release --base-href /foreverone-app/`, then copy `build/web/.` into `C:\xampp\htdocs\foreverone-app\`. Check the build's exit status.
- Screenshots for review go in `docs/screens_check/` (gitignored).
- Web screenshots without signing in: `MSYS_NO_PATHCONV=1 flutter test tool/web_screens_test.dart --dart-define=ONLY=04e_sale_invoice_documents` (v1.4 shots: `04e_sale_invoice_documents`, `04f_sale_cancelled_documents`, `25c_company`; v1.3: `04c`, `04d`, `18d`, `18e`; add `--dart-define=LANG=fr` for French). Run one shot per command: several in one run report failures even though every PNG is written. Its data cache `test/fixtures/web/` goes stale (an old `profile.json` hides the cancel and Correct buttons). Delete the folder to refetch from the demo database.

## Open ideas, not done
- The admin's Copilot history holds the whole company's questions (everyone else sees only their own). It could show who asked each one.
- **Refunds:** cancelling (or correcting) a sale that has payments needs a refund / reversal flow: record the money going back, then cancel. It is refused for now (`SALE_HAS_PAYMENTS`), and Correct is hidden on such sales.
- **Purchase debit notes:** a cancelled purchase has no number of its own (no "avoir fournisseur" / debit note) and no PDF. Only the cancelled status, the reason and the stock movement.
- **E-invoicing through TTN (El Fatoora):** required in Tunisia since 2026. Invoices must be sent as signed electronic invoices (TEIF XML) through Tunisie TradeNet, with the seller's electronic signature (certificate from the ANCE / TunTrust), the TTN reference and a QR code printed on the PDF. Today's PDF is a plain printout: it has no signature, no QR code and is not sent to TTN. Needs: a TEIF export of the invoice, signing, the TTN API, storing the TTN reference and QR on the sale, then printing them on `InvoiceService`.
- The timbre fiscal is shown with 2 decimals (1.00 DT) like every amount in the app. Millimes (3 decimals) would need the money columns and formatting changed everywhere.
- Purchases have no timbre fiscal field (supplier invoices). Add one if purchase totals must match supplier invoices to the millime.
- `file_picker` is pinned to 10.x: 11.x skips the Kotlin plugin on AGP 9 and needs `android.builtInKotlin=true`, which this project's template turns off. Both `file_picker` and `share_plus` show Flutter's "plugins that apply Kotlin Gradle Plugin" warning; revisit when they move to built-in Kotlin.
- Correct is two steps (cancel, then a new sale). An atomic "replace" endpoint would avoid a cancelled sale with no replacement when the user leaves New sale.
- The older web shot `04b_sales_overdue` taps an "Overdue 3" filter that no longer matches the demo data, so it fails.
- In widget tests at 1440 px with the test font, the web sales/purchases table overflows its name cell when the side panel opens. The v1.3 web tests use 1920 px.
- Re-enable a cancelled document is not possible by design. Nothing "uncancels".
- Revenue excl. VAT is not split by VAT rate anywhere.
- App tests cover leaving forms (New sale × and Android Back, confirm without asking, customer, supplier, product, purchase, payment, stock movement pushed from a product, and Stock movement as a tab: tab switch, Back, menu; as a menu page: ← and Back) and the timbre switch (company on, individual off, switched either way, value sent), Sales and Follow-ups cancel UI, the locked sale (no Edit, Edit notes, Correct, credit note), the locked purchase (Correct vs Edit) and v1.4 (Documents with Open / Download / Share, timbre rows, New sale total, Company admin-only and saving). The purchases Cancel dialog itself has backend tests only.
- Stop leftover background `flutter run` processes if any are still around.
