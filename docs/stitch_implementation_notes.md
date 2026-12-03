# Stitch design → Flutter: points to fix during implementation

Small inconsistencies in the Stitch mobile designs ("Forever One Mobile") that are NOT regenerated. When the design is implemented in Flutter, apply one rule everywhere instead of copying the screen. Data on every screen comes from the API, never from the mock-ups.

## Status colours: one set everywhere
Implemented once as `AppStatusPill` (lib/shared/widgets/app_status_pill.dart); the colour comes from the status, never from the screen.
- Unpaid / Low stock / To pay: amber (warning).
- Partially paid / Pending delivery: blue (info). Decision (2026-12-02): Partially paid is blue, not amber.
- Paid / In stock / Active / Settled / Up to date: green (success).
- Overdue / Out of stock / Late delivery: red (danger).
- Neutral information (Delivered, Received): grey.
- Seen wrong in Stitch:
  - "Unpaid" pills grey-blue on **Customer details** and **Invoice FAC-2026-0065** (rule: amber). "Partially paid" there and on **Sales** must be the standard blue pill.
  - "Low stock" pills and the "Low stock" summary card grey-blue on **Stock** and **Insights** (amber on Home and Notifications).
  - "Paid" pill grey on **Home** recent activity (green elsewhere).
  - Late delivery dot amber on **Notifications** (rule: red).

## Top bar: two kinds only
- Main screens (Home, Sales, Stock, Customers, More): ☰ menu on the left, title, notification bell with count on the right.
- Detail screens (invoice, customer, payment, notifications, forms): back arrow (or × for forms opened as a sheet) and the title only. No account button, print or share icons. Exception: My profile keeps its edit (pencil) icon, as in the app.
- Seen wrong in Stitch: account button at the top right of **Notifications**, and next to the bell on all five main screens.
- Decision (2026-11-18): no account button anywhere. The user is shown in the drawer, on More and in the Home greeting.

## Titles and labels
- Sentence case everywhere: "Scan a document", not "Scan A Document" as on **Scanner** and **Scanner review**.
- Same for "My profile" (Stitch: "My Profile"), "Audit log" (Stitch: "Audit Log"), "New product" (Stitch: "New Product") and "Customer details" (Stitch: "Customer Details").
- One wording per action: Invoice says "Record a payment", Payment says "Record the payment". Use the app's label on both.
- Add buttons: "New sale", "New product", but Customers shows "Customer". Use the app's labels ("New …") consistently.
- Drawer (decision 2026-12-02): "Sales", not "Invoices" (same name as the bottom bar and the screen title), and "Stock movements", not "Movements".

## Bottom bar
- Home tab icon: a house, the same on every screen (Stitch: grid on Home, shop on the other four).

## Fonts
- One font family for figures: Home shows amounts in a monospaced font, every other screen in the regular font. Use the regular font with tabular figures everywhere.

## Logo
- One logo everywhere: Login/Home/Sales show the blocks logo, Sign up shows a "1" logo.

## Sign up
- The grey band at the top behind the back arrow must go: same plain background as Login.
- Stitch's placeholders use the demo names ("e.g. Épicerie El Baraka", "e.g. Mohamed Trabelsi"). Keep the app's own neutral placeholders; a new company must not see the demo shop's names.

## Data shown in the mock-ups
- Some mock-up figures disagree with the database (Home: Café Majestic 75.92 DT shown "Paid", purchase dated 17/11 instead of 13/11; Sales: two dates). Ignore them: the app shows live data from the API.

## Other
- Stock: the floating "New product" button must not cover the last row (the app keeps a bottom gap).

## Screens added 2026-11-22 (kept as generated, fix in Flutter)
- **Product details** (Concentré de tomate 800 g):
  - Title reads "Product Details": use sentence case, "Product details".
  - "Out" rows in Stock history use an up-right arrow; use the app's out icon (the same one as the Stock movement screen) so In and Out read clearly.
- **Warehouses**: the "Active" pills are blue; Active is green (success), like Users.
- **Supplier details** (SOTUPRODIS Sfax):
  - Title reads "Supplier Details": use sentence case, "Supplier details".
  - "Paid" pills in Purchase history use a brighter green than the rest of the app; use the standard success pill.
- **Users**: "Active" pills have green text on a blue tint; use the standard green success pill.
- **Suppliers**: the amounts owed in the rows are amber; the app shows them in the normal text colour (only the "To pay" pill and the summary figure are amber).
- **New purchase**: title reads "New Purchase": use sentence case, "New purchase".
- All new list screens reached from More (Categories, Purchases, Suppliers, Warehouses, Users): back arrow and title only, no account button, no company name label under the top bar.
- Purchase status "Pending delivery" is blue (info); "Late delivery" is red; "To pay" amber; "Paid" green.

## Step 7 review (2026-12-03)
- Every screen checked on the Pixel 9 against Stitch, in English and French. Screenshots: docs/screens_check/step_7.
- Sales: a filter button (sort by date or amount, filter by status) opens a "Sort and filter" sheet. No download button: there is no export.
- Stock: the barcode button opens the camera scanner (mobile_scanner) and opens the matching product; a refused camera shows how to allow it.
- Home recent activity shows each sale's payment status pill (and each purchase's status pill).
- A payment opened from a customer's history shows the due date (and "Overdue").
- Phone lists: "This week" is the calendar week from Monday.
- Same words everywhere: the drawer says "Home" and "Stock" (like the bottom bar), Home's menu says "New product" (like the Stock button).
- The PDF report uses the new style: Inter, navy logo tile, the app's pill colours (Paid green, Overdue red, Partially paid blue, Unpaid amber).

## Full end-to-end check: paused 2026-12-03 (to continue)
Code is unchanged since 45f0c9e (app) and 7be86d6 (backend); nothing is half-done in the code.

**Where it stopped:** Part B, just before flow 4 (New customer, edit, delete).
- Done: Part A (every screen, scrolled; Login and Sign up after logging out and back in), flows 1, 2, 3 and 5.
- Screenshots so far: docs/screens_check/full_check_wip/ (119 PNG + manifest.txt with titles; not committed on purpose, and not ignored by git, so don't add it by mistake). The capture scripts are copied there as _tools_*.

**Left to do:**
1. Flow 4: new customer, edit it, delete it (Delete is under a long press on the list row).
2. Flow 6: ask AI Copilot "Which products risk running out?".
3. Flow 7: generate the PDF report (Home ⋮ menu) and screenshot its first page.
4. Flow 8: French: Home, Sales, Stock and the drawer; then back to English.
5. Build docs/screens_check/full_check.pdf (summary page of problems first; 1–2 shots per page with title and note; under 20 MB, so JPEG at about 600 px wide; HTML printed with headless Edge, since PHP has no GD and Python has no PIL). Don't commit it.
6. Rerun database/seed_demo.php: the check left a test sale (Mongi Sassi 31.03 DT, paid), a received purchase (SOTUPRODIS 80.92 DT, to pay), and a stock Out of 4 for Concentré de tomate (7 → 27 → 23). The test category and product were already deleted.
7. Report the PDF size.

**Problems found so far (for the summary page):**
- New sales and purchases made in the app get no invoice or order number unless one is typed in, so their pages are titled "Sale" / "Purchase".
- New product: the "PRD-018" product code is only a hint; it isn't filled in, so the product has no code.
- Prices: the New sale product list and invoice lines show prices before VAT (Sucre 2.60), while Stock and the New sale lines show them with VAT (2.78).
- New sale product list: out-of-stock products (Semoule fine) aren't marked.
- "Pay full amount" fills in 21.030 (three decimals).
- Users: "Last login —" for ventes@ and stock@ although the Audit log shows them signing in (the seed doesn't set last_login_at).
- Sales filter: the status counts overlap (All 71, but Unpaid 27 + Overdue 11 + Paid 44 = 82); Unpaid includes the overdue and partly paid sales.
- Suppliers: a phone number splits over two lines ("71 234 / 510").
- Purchases list: dates read 03/12/2026 while Sales reads 3 Dec 2026; with a "Pending delivery" pill in view, names wrap or get cut ("Société Tunisienne de C…").
- New purchase: "Concentré de tomate 800 / g" wraps with the unit alone on the second line.
- Edit buttons differ: tinted with no icon on a sale, outlined with a pencil on a purchase.
- Deleting a product, category or customer is only possible with a long press on the list row (nothing hints at it); in that sheet the icons sit right against the left edge.
- Stock movement: the reason typed in ("Damaged cans") isn't shown in the product's stock history.
- More › "Stock movements" opens the "Stock movement" form, not a list of movements.
- Logout dialog: title "Log out?" but the button says "Logout".
- Insights title "Insights & Forecasts" isn't in sentence case (the menu says "Insights").
- New category: two of the colour swatches are almost the same dark navy.
- Notification bell stayed at 16 after the tomato stopped being low stock (to recheck on Home after a refresh).
- Not app bugs: the emulator clock is in GMT (an hour behind the PC), and its floating keyboard covers part of forms.
- Checked and correct: Sales totals; Customers' balance matches Sales' "To collect"; stock value matches the warehouses; VAT on sales and purchases; partial and full payment; stock after receiving and after the Out movement.
