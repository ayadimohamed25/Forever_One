# Forever One: handover

## Versions
| Repo | Path | Latest tag | Branch |
|---|---|---|---|
| Flutter app | `D:\foreverone` | `v1.2` | `main` |
| PHP backend | `C:\xampp\htdocs\forever-one-backend` | `v1.2` | `main` |

Earlier tags: v1.0 (redesign + READMEs), v1.1 (role checks), v1.1.1 (sales rep can read the warehouse list), v1.1.2 (test database, follow-up score, seed counters).

v1.2: sales and purchases are cancelled, never deleted. Revenue is shown excl. VAT. Follow-up cards show what is owed and what is overdue.

## Rules that hold everywhere
- **Cancel, don't delete.** A cancelled sale keeps its FAC number and gets an AV-YYYY-NNNN credit note. Stock returns through a visible `return` movement and movements are never removed. A reason is required and goes into the audit log. A document with payments cannot be cancelled. A cancelled purchase keeps its BC number and its stock goes back out.
- Cancelled documents do not count in revenue, To collect, overdue, follow-ups, alerts, notifications or the Copilot.
- **Revenue is excl. VAT** (FR: CA HT). Invoiced, To collect and payables stay incl. VAT (FR: TTC).
- Invoice, credit note and purchase numbers have no gaps.
- The Follow-ups score only sorts. The cards show the owed and overdue amounts.
- Owner UI requests apply to both phone and web.

## What each role can do
The backend (`src/Core/Permissions.php`) decides. The app hides what a role can't use (`ref.can('perm')`).

| Role | Can |
|---|---|
| **admin** | Everything, including users, cancelling sales and purchases. |
| **finance** | Dashboard, reports, audit, customers and suppliers (read and edit), sales (create, edit, **cancel**), purchases (create, edit, **cancel**), payments, products and warehouses (read, including stock per warehouse), Copilot, insights. |
| **stock** (stock manager) | Dashboard, products, warehouses (create, edit, stock per warehouse), stock movements, suppliers (read), purchases (create, edit, not cancel), document scan, Copilot, insights. No customers, sales, payments or revenue. |
| **commercial** (sales rep) | Dashboard, customers (read and edit), sales (create, edit, not cancel), payments, products and stock (read), warehouse names only (for New sale), Copilot, insights. No suppliers, purchases, stock value or per-warehouse stock. |
| **employee** | Read-only: dashboard, products, stock, customers, sales. Can scan documents. |
| **auditor** | Read-only on almost everything, plus audit log and reports. Changes nothing. |

## Run the tests
Tests never touch the demo database. They build their own `forever_one_test` database (schema, then migrate, then seed) and refuse to run on a database whose name doesn't end in `_test`. MySQL (XAMPP) must be running.

```bash
# Backend
cd C:\xampp\htdocs\forever-one-backend
php tests/roles_check.php        # roles, cancel flow, numbering, revenue excl. VAT
php tests/follow_ups_check.php   # follow-up score, cancelled sales excluded

# App
cd D:\foreverone
flutter analyze
flutter test                     # 242 tests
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
- Phone (Pixel 9 emulator): `flutter run -d emulator-5554 --release` (about 4 minutes).
- Web: `cd D:/foreverone && MSYS_NO_PATHCONV=1 flutter build web --release --base-href /foreverone-app/`, then copy `build/web/.` into `C:\xampp\htdocs\foreverone-app\`. Check the build's exit status.
- Screenshots for review go in `docs/screens_check/` (gitignored).

## Open ideas, not done
- **Editing a confirmed invoice** rewrites its stock movements. Consider locking edits and requiring cancel and reissue.
- Printable credit note (PDF) for AV numbers. For now it is only a number on the cancelled invoice.
- Cancelling a sale that has payments: refund / reversal flow. It is refused for now.
- Purchases have no "debit note" number. Only the cancelled status and the stock movement.
- Re-enable a cancelled document is not possible by design. Nothing "uncancels".
- Revenue excl. VAT is not split by VAT rate anywhere.
- App tests cover Sales and Follow-ups cancel UI. The purchases Cancel UI has backend tests only.
- Stop leftover background `flutter run` processes if any are still around.
