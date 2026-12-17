# Forever One

Forever One is an ERP for small businesses (shops, wholesalers, workshops). It keeps one company's stock, sales, purchases and money in one place, and adds an AI assistant that reads the numbers for you.

This repo is the **Flutter app** (Android, web and desktop). The API lives in the PHP backend repo, [Forever_One_Backend](https://github.com/ayadimohamed25/Forever_One_Backend).

## Features

- **Sales and purchases**: numbered invoices (FAC-YYYY-NNNN) and purchase orders (BC-YYYY-NNNN), line items, VAT, edit, PDF.
- **Stock**: products, categories, warehouses, movements, low-stock and out-of-stock alerts.
- **Customers and suppliers**: contact details, balances, history.
- **Payments**: partial and full payments against invoices and orders, "Amount owed" and overdue tracking.
- **AI Copilot**: ask questions about your own data (revenue, what to reorder, who owes you) in English or French.
- **OCR scanner**: photograph a supplier invoice or delivery note and confirm the extracted lines.
- **Forecasts**: days of stock left, dormant products and customer scoring.
- **PDF report**: a director's report for the month.
- **Roles and permissions**: admin, finance, stock, commercial, employee and auditor; the menu and the route guard follow the permissions.
- **Audit log** of who did what.
- **English and French**, switchable in the app.
- **Mobile and web**: drawer on phones, sidebar and tables from 840px; every page has its own URL on web.

## Tech stack

Flutter 3.44 / Dart 3.12, Riverpod (state), go_router (routing), Dio (HTTP), flutter_secure_storage (token), fl_chart (charts), image_picker and mobile_scanner (scan), `flutter gen-l10n` (EN/FR). Backend: PHP, MySQL/MariaDB (see the backend README).

## Install and run

1. Set up the backend first (XAMPP, database, `.env`, `php database/seed_demo.php`). Steps are in the backend README. It must be served at `http://localhost/forever-one-backend/public/index.php/api/v1`.
2. Install Flutter 3.44 (stable), then:

```bash
flutter pub get

# Android emulator (default API address 10.0.2.2 = the PC's localhost)
flutter run

# Web or desktop: point the app at your backend
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost/forever-one-backend/public/index.php/api/v1
```

Web build served by XAMPP: `flutter build web --release --base-href /foreverone-app/ --dart-define=API_BASE_URL=...`, then copy `build/web` to `htdocs/foreverone-app`. (On Git Bash for Windows, prefix with `MSYS_NO_PATHCONV=1`.)

The app holds no API keys. The Gemini key stays in the backend `.env`.

## Demo accounts

After `php database/seed_demo.php` (company "Épicerie El Baraka"):

| Role | Email |
|---|---|
| Admin | `admin@elbaraka.tn` |
| Stock | `stock@elbaraka.tn` |
| Commercial (sales) | `ventes@elbaraka.tn` |

The demo password is set at the top of `database/seed_demo.php` in the backend repo. Change it before any real use.

## Check it

```bash
flutter analyze
flutter test
```

## Where things are

| Path | What |
|---|---|
| `lib/core/router/app_router.dart` | Routes. Signed-in screens live in a `ShellRoute` (drawer on phones, sidebar from 840px). |
| `lib/core/router/app_destinations.dart` | Every top-level screen with its permission. One list drives both the menu and the route guard. |
| `lib/core/router/auth_redirect.dart` | The route guard, as a pure, unit-tested function. |
| `lib/features/auth/presentation/providers/auth_provider.dart` | Session: restore on launch, login, logout, 401 handling. |
| `lib/core/theme/` | Colour tokens and type scale. See `DESIGN.md`. |
| `lib/shared/widgets/` | Shared components: shell, sidebar, headers, cards, states. |
| `lib/l10n/` | `app_en.arb` / `app_fr.arb`; run `flutter gen-l10n` after editing. |

### Adding a screen

1. Add a `GoRoute` inside the `ShellRoute` in `app_router.dart`.
2. Add one `AppDestination` (route, icon, label, permission, section) to `app_destinations.dart`.

The menu item and the permission guard follow automatically. In the page, use `AppPageHeader`, and `AppSkeletonList` / `AppErrorState` / `AppEmptyState` for the loading, failed and empty states.
