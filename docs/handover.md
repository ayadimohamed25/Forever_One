# Forever One: handover

## Versions
| Repo | Path | Latest tag | Branch |
|---|---|---|---|
| Flutter app | `D:\foreverone` | `v1.3` | `main` |
| PHP backend | `C:\xampp\htdocs\forever-one-backend` | `v1.3` | `main` |

Earlier tags: v1.0 (redesign + READMEs), v1.1 (role checks), v1.1.1 (sales rep can read the warehouse list), v1.1.2 (test database, follow-up score, seed counters).

v1.2: sales and purchases are cancelled, never deleted. Revenue is shown excl. VAT. Follow-up cards show what is owed and what is overdue.

v1.3: confirmed sales and received purchases are locked (only their notes change). Admin and finance fix them with **Correct** (cancel, then a new document pre-filled with the same lines). A cancelled sale has a printable credit note (PDF).

## Rules that hold everywhere
- **Cancel, don't delete.** A cancelled sale keeps its FAC number and gets an AV-YYYY-NNNN credit note. Stock returns through a visible `return` movement and movements are never removed. A reason is required and goes into the audit log. A document with payments cannot be cancelled. A cancelled purchase keeps its BC number and its stock goes back out.
- Cancelled documents do not count in revenue, To collect, overdue, follow-ups, alerts, notifications or the Copilot.
- **Revenue is excl. VAT** (FR: CA HT). Invoiced, To collect and payables stay incl. VAT (FR: TTC).
- **A confirmed sale is locked.** Lines, quantities, prices, customer, warehouse and dates can't change, through the API (`POST /sales/update` answers 409 `SALE_LOCKED`) or the app (no Edit button anywhere, phone or web). Only the notes change (`POST /sales/notes`). Only drafts are editable, and the app never creates drafts today.
- **Correct** (admin and finance, `cancel_sales`): asks for the reason, cancels the sale (credit note, stock back), then opens New sale pre-filled with the same customer, warehouse and lines, with a note "Corrects FAC-…". Confirming gives the next FAC number. If the user leaves New sale without confirming, the old sale stays cancelled with no replacement (the form asks before leaving). Hidden on a sale with payments, which can't be cancelled.
- **Received purchases follow the same rule:** `POST /purchases/update` answers 409 `PURCHASE_LOCKED` once received, notes via `POST /purchases/notes`, and Correct for admin and finance (`cancel_purchases`). A purchase still waiting for delivery moved no stock and stays editable.
- **Credit note PDF:** `GET /sales/credit-note?id=…&lang=fr|en` (`view_sales`) on a cancelled sale. It shows the AV number, the original FAC number and date, the customer, the reason, who cancelled it, the lines and the credited amounts excl. VAT, VAT and incl. VAT. Same style as the director report (`CreditNoteService`, dompdf, Inter). In the app: "Credit note (PDF)" on the cancelled sale (phone button, web panel, row menu). There is no invoice PDF for confirmed sales yet.
- Invoice, credit note and purchase numbers have no gaps.
- A new sale stores and returns its totals rounded to 2 decimals (the columns are `decimal(10,2)`), so the "Sale FAC-… created" message and the list show the same amount.
- The Follow-ups score only sorts. The cards show the owed and overdue amounts.
- Owner UI requests apply to both phone and web.

## What each role can do
The backend (`src/Core/Permissions.php`) decides. The app hides what a role can't use (`ref.can('perm')`).

| Role | Can |
|---|---|
| **admin** | Everything, including users, cancelling sales and purchases. |
| **finance** | Dashboard, reports, audit, customers and suppliers (read and edit), sales (create, notes, **cancel, Correct**), purchases (create, notes, **cancel, Correct**), payments, products and warehouses (read, including stock per warehouse), Copilot, insights. |
| **stock** (stock manager) | Dashboard, products, warehouses (create, edit, stock per warehouse), stock movements, suppliers (read), purchases (create, edit while pending, notes, not cancel or Correct), document scan, Copilot, insights. No customers, sales, payments or revenue. |
| **commercial** (sales rep) | Dashboard, customers (read and edit), sales (create, notes, not cancel or Correct), payments, products and stock (read), warehouse names only (for New sale), Copilot, insights. No suppliers, purchases, stock value or per-warehouse stock. |
| **employee** | Read-only: dashboard, products, stock, customers, sales. Can scan documents. |
| **auditor** | Read-only on almost everything, plus audit log and reports. Changes nothing. |

## Run the tests
Tests never touch the demo database. They build their own `forever_one_test` database (schema, then migrate, then seed) and refuse to run on a database whose name doesn't end in `_test`. MySQL (XAMPP) must be running.

```bash
# Backend
cd C:\xampp\htdocs\forever-one-backend
php tests/roles_check.php        # roles, cancel flow, locked sales and purchases, Correct, credit note PDF, numbering, revenue excl. VAT
php tests/follow_ups_check.php   # follow-up score, cancelled sales excluded

# App
cd D:\foreverone
flutter analyze
flutter test                     # 250 tests
git checkout macos/Flutter/GeneratedPluginRegistrant.swift   # flutter modifies it
```

## Reseed the demo
```bash
cd C:\xampp\htdocs\forever-one-backend
php database/migrate.php     # idempotent, brings the schema up to date
php database/seed_demo.php   # resets the demo data and counters
```
It creates the company "Épicerie El Baraka", 71 sales (FAC-2026-0001 to 0071, one of them cancelled with credit note AV-2026-0001), the purchases and the demo users (`admin@`, `stock@`, `ventes@elbaraka.tn`). The demo password is `DEMO_PASSWORD` in `database/seed_demo.php`. Do not copy it into docs or commits.

## Build and install
- Phone (Pixel 9 emulator): `flutter build apk --release`, then `adb -s emulator-5554 install -r build/app/outputs/flutter-apk/app-release.apk`. This leaves no background `flutter run` behind. `flutter run -d emulator-5554 --release` also works (about 4 minutes).
- Web: `cd D:/foreverone && MSYS_NO_PATHCONV=1 flutter build web --release --base-href /foreverone-app/`, then copy `build/web/.` into `C:\xampp\htdocs\foreverone-app\`. Check the build's exit status.
- Screenshots for review go in `docs/screens_check/` (gitignored).
- Web screenshots without signing in: `MSYS_NO_PATHCONV=1 flutter test tool/web_screens_test.dart --dart-define=ONLY=04c_sale_confirmed_locked,04d_sale_cancelled_credit_note,18d_purchase_received_locked,18e_purchase_pending_editable`. Run one shot per command: several in one run report failures even though every PNG is written. Its data cache `test/fixtures/web/` goes stale (an old `profile.json` hides the cancel and Correct buttons). Delete the folder to refetch from the demo database.

## Open ideas, not done
- **Refunds:** cancelling (or correcting) a sale that has payments needs a refund / reversal flow: record the money going back, then cancel. It is refused for now (`SALE_HAS_PAYMENTS`), and Correct is hidden on such sales.
- **Purchase debit notes:** a cancelled purchase has no number of its own (no "avoir fournisseur" / debit note) and no PDF. Only the cancelled status, the reason and the stock movement.
- Invoice PDF for confirmed sales (FAC-…). The credit note PDF's layout (`CreditNoteService`) is ready to reuse.
- Correct is two steps (cancel, then a new sale). An atomic "replace" endpoint would avoid a cancelled sale with no replacement when the user leaves New sale.
- The older web shot `04b_sales_overdue` taps an "Overdue 3" filter that no longer matches the demo data, so it fails.
- In widget tests at 1440 px with the test font, the web sales/purchases table overflows its name cell when the side panel opens. The v1.3 web tests use 1920 px.
- Re-enable a cancelled document is not possible by design. Nothing "uncancels".
- Revenue excl. VAT is not split by VAT rate anywhere.
- App tests cover Sales and Follow-ups cancel UI, the locked sale (no Edit, Edit notes, Correct, credit note) and the locked purchase (Correct vs Edit). The purchases Cancel dialog itself has backend tests only.
- Stop leftover background `flutter run` processes if any are still around.
