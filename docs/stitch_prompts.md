# Forever One — Google Stitch prompts

Two Stitch projects: an **App** project for the mobile prompts (M1–M7) and a **Web** project for the desktop prompts (W1–W7). Send the mobile prompts in order, in the same chat, so the style carries over. The web screens are generated one by one (see W1).

Owner's requirements (phone AND web): bottom bar plus a ☰ menu on the left on phone, left sidebar on web, notification bell, alerts at the top of the dashboard, structured tables, categories reachable from the dashboard, no internal IDs or codes under the items, empty login.

---

## M1 — Mobile · main prompt: app, design system, login, home

```
Design the phone app of "Forever One", a professional ERP for small Tunisian businesses (wholesale grocery, cafés, restaurants). Demo company: "Épicerie El Baraka" in Sfax. It manages sales invoices, purchases, stock, customers, suppliers and payments, with AI insights. Currency is Tunisian dinar written "1 942.72 DT"; dates dd/MM/yyyy; UI in English, product and company names in French.

STYLE: serious, modern business software in the spirit of the Stripe, Odoo and Zoho mobile apps. Not a lifestyle or consumer app: no illustrations, no decorative gradients, no emoji. Propose a professional palette for business software: a deep blue or neutral primary colour, NOT purple or violet (the owner rejected violet), dark navy for the side menu, clean neutral backgrounds. Status colours: success green, warning amber, danger red, each as dark text on a soft background, used for status pills and figures. Clear typographic hierarchy with large, tabular figures for money. Comfortable touch targets. You decide the spacing, card style and visual details: aim for something more polished than a standard admin template.

DATA RULES: never show internal IDs, database codes or product codes under list items. Lists show names, dates, amounts and statuses only.

NAVIGATION on every main screen (Home, Sales, Stock, Customers, More):
- Bottom bar with 5 tabs: Home, Sales, Stock, Customers, More.
- A ☰ menu button at the top LEFT. It opens a dark navy side drawer: the user on top ("Mohamed Trabelsi", "Administrator · Épicerie El Baraka"), then the full navigation: Overview · Sales (Invoices, Customers) · Purchasing (Purchases, Suppliers) · Inventory (Products, Categories, Warehouses, Stock movements) · Intelligence (Insights, AI Copilot, Scanner) · Administration (Users, Audit log); at the bottom Language EN/FR and Logout. Show the drawer open as an extra screen.
- A notification bell with a red count "13" at the top right.

SCREEN 1 — Login: app logo and name "Forever One", title "Login", subtitle "Access your management space", Email and Password fields left EMPTY (no pre-filled values, password show/hide), "Sign in" button, "No account yet? Create an account", EN/FR switch, footer "ForeverSoftware © 2026".

SCREEN 2 — Home (dashboard), top to bottom:
1. Alert strip at the very top: "13 alerts · 8 overdue payments · 1 out of stock · 3 low stock — See all".
2. ☰ button, date "Wednesday 18 November 2026", greeting "Good morning, Mohamed"; AI assistant button and bell on the right.
3. Revenue card: "Revenue this month" 1 942.72 DT, "+13.0%" badge, "vs last month (1 719.90 DT)", line chart of this period vs previous period, period switch 7D / 30D / 90D / 12M.
4. Main action "New sale" within thumb reach, plus Scan and a "More" menu (Download PDF report, New purchase, Add product, Categories).
5. Four figures: Cash position +454.99 DT (net, positive, green) · Overdue 555.77 DT (8 overdue invoices) · Stock value 4 580.30 DT · To reorder 4 (low or out of stock). Stock value and To reorder lead to Products and Categories.
6. "Needs attention": Semoule fine 5 kg — 0 left · minimum 15; Concentré de tomate 800 g — 7 left · minimum 20; Restaurant Le Golfe — 33 days overdue · 131.38 DT.
7. "Recent activity": Café Majestic · Sale · 17/11/2026 · +75.92 DT; Société Tunisienne de Café · Purchase · −444.77 DT.
```

---

## M2 — Mobile · list screens

```
Same phone app, same bottom bar, ☰ menu and bell. Design the list screens. Each has a title with a count ("Sales — 65 sales"), a search field directly under the title, a few summary figures, status filters with counts, a sort option, and a list of rows. No column headers and no codes under the names. The main "add" action stays reachable without covering the last row. You decide the row and card styling.

1. Sales: figures Invoiced 7 247.04 DT, Paid 5 186.70 DT, To collect 2 060.34 DT, Overdue 555.77 DT. Filters All 65 · Unpaid 22 · Partially paid 3 · Overdue 8 · Paid 43. Rows grouped by Today, Yesterday, This week, This month, October 2026. Each row: customer initials, customer name, date, amount and status pill. Examples: Café Majestic 75.92 DT Unpaid · Restaurant Le Golfe 117.81 DT Partially paid · Hôtel Les Oliviers 169.81 DT Unpaid. Action "New sale".
2. Stock (Products): search finds names, product codes and barcodes, but codes are not displayed in the list. Category filters (All categories, Boissons, Emballage, Épicerie sèche, Hygiène, Produits frais); figures Products 17, Stock value 4 580.30 DT, Low stock 3, Out of stock 1. Row: product name, category and price under it ("Épicerie sèche · 5.83 DT"), stock on the right as "7 left" with a small level indicator (ok / low / out). Semoule fine 5 kg is "Out of stock". Action "Product".
3. Customers: rows with initials, name, phone, balance and status (Unpaid, Up to date, Over limit); a settled customer shows "—" instead of 0.00 DT. Figures: Customers 7, Outstanding balance 2 060.34 DT, Over limit 0 (zero is neutral, never red).
4. More tab: account card (Mohamed Trabelsi, Administrator · Épicerie El Baraka), then grouped entries: Purchasing (Purchases "2 to receive", Suppliers) · Inventory (Categories, Warehouses, Stock movements) · Intelligence (Insights "3 new", AI Copilot, Scanner) · Administration (Users, Audit log) · Settings (Language EN/FR, Logout).
```

---

## M3 — Mobile · detail pages

```
Same phone app. Detail screens open full screen with a back arrow. Invoice numbers appear only here (invoice detail and payment), never in lists.

1. Invoice FAC-2026-0064 (the number is the screen title): customer Snack Chez Ali, status Unpaid, "Issued 11/11/2026 · Due 26/11/2026", total 202.45 DT, paid vs remaining progress (Paid 0.00 DT, Balance 202.45 DT), totals (Subtotal excl. VAT 174.30, VAT 28.15, Total incl. VAT 202.45, Paid 0.00, Balance 202.45 DT), lines "Savon liquide 5 L × 2 — 42.00 DT", "Sacs kraft 1 kg (x100) × 3 — 49.50 DT", "Thé vert Sultan 250 g × 12 — 82.80 DT". Actions within thumb reach: "Record a payment" (main) and "Edit".
2. Customer Café Majestic: initials, name, "Last order: 18 days ago"; quick actions Call, Message, Email, Edit; Outstanding balance 479.02 DT, Orders 9; credit usage 479.02 / 6 000.00 DT; purchases per month over 6 months; recent invoices with dates, amounts and status.
3. Payment: title "Payment", subtitle "Restaurant Le Golfe · FAC-2026-0057"; balance due 131.38 DT, 0 % settled, Total 131.38 DT, Already paid 0.00 DT, Remaining due 131.38 DT; Amount field, "Pay full amount", method Cash / Bank transfer / Check, "Record the payment".
4. Notifications: groups Out of stock (Semoule fine 5 kg — 0 left · minimum 15), Low stock (Concentré de tomate 800 g — 7 left · minimum 20; Yaourt nature (pack 8); Eau minérale Safia 1.5 L (pack 6)), Overdue customer payments (Restaurant Le Golfe — 33 days overdue — 131.38 DT; Supérette Ennour — 23 days overdue — 105.91 DT). Amounts on the right for payments only.
```

---

## M4 — Mobile · forms

```
Same phone app. Forms open as a full-screen sheet with a close (×) button; the save action is always reachable at the bottom.

1. New sale: customer picker showing the chosen customer (Restaurant El Medina, "Owes 1 240.00 DT · limit 5 000.00", Change); items with quantity steppers ("Huile d'olive extra 1 L — 18.90 · 46 in stock", "Pâtes spaghetti 500 g — only 7 in stock" as a warning); "Add product" and "Scan barcode"; payment Cash / Card / Transfer / Later; total "556.45 DT · 79 items · VAT included"; "Create invoice".
2. Product form in sections: General info (Name, Product code, Barcode, Category, Default supplier, Description, Active) · Pricing and VAT (Price excl. VAT, Cost, VAT rate 7 / 13 / 19 %) · Units and packaging (Sale unit, Purchase unit, Units per purchase) · Stock settings (Minimum, Maximum, Shelf location) · Notes.
3. Customer form: General info (Type Company / Individual, Name, Contact, Phone, Email, Address, Tax ID) · Commercial info (Credit limit, Payment terms in days) · Notes.
4. Stock movement: choose the type (In, Out, Transfer, Correction), then Product, Warehouse, Quantity, Note (optional), "Record movement".
```

---

## M5 — Mobile · AI and insights

```
Same phone app; these screens open from More or the ☰ drawer, with a back arrow.

1. Insights: tabs Stock, Dormant, Follow-ups. Stock: products with days of coverage and daily sales ("3 days of coverage · 2.14/day"), stock vs minimum, suggested quantity to order ("+78"), status Out of stock / Low stock / OK (Semoule fine 5 kg 0 / 15 +54; Concentré de tomate 800 g 7 / 20 +78). Dormant: products with no sale in 30+ days (Thon à l'huile d'olive 160 g, Papier essuie-tout (pack 6), Barquettes aluminium (x50)). Follow-ups: customers to chase, with a short reason and one action each.
2. AI Copilot: empty state "Ask your business — Ask a question about your sales, stock or customers", suggestions "Which products risk running out?", "Which customers owe me money?", "Give me a summary of my activity"; then a conversation with a short answer and a small table of figures; question field and send button.
3. Scanner: "Photograph an invoice — Amounts will be extracted automatically", Camera and Gallery (equal importance), then a review of the extracted supplier, date, lines and total with "Confirm" and "Retake".
```

---

## M6 — Mobile · profile, audit log, sign up

```
Same phone app.
1. Profile: Mohamed Trabelsi, admin@elbaraka.tn, Administrator; Email, Phone 74 401 220, Company Épicerie El Baraka, Access rights "23 permissions"; Change password; Logout.
2. Audit log: "25 entries", filters (All, Sales, Purchases, Payments, Products, Stock, Customers, Suppliers, Users, AI, Documents, Logins, Reports); entries with action ("Sale created", "Signed in", "Report generated", "Customer updated", "Purchase received", "Stock movement"), user email, date and time, and one detail ("75.92 DT", "Director report", "Out · × 1", "Restaurant Le Golfe"). No IDs.
3. Sign up: same look as the login, all fields empty: Company name, Full name, Email, Password, "Create account".
```

---

## M7 — Mobile · final check

```
Review every screen of this project against these rules and fix any screen that breaks one: bottom bar with Home, Sales, Stock, Customers, More plus a ☰ menu at the top left on every main screen; notification bell with a count; alert strip at the top of Home; structured lists; Categories reachable from Home; no internal IDs, product codes or invoice numbers under list items; empty login; no purple or violet; consistent colours, type and status pills everywhere.
```

---

## W1 — Web · shared block (starts every web prompt)

The web screens copy the FINAL mobile app: same names, labels, features, statuses and colours. Figures are the El Baraka database on 15/12/2026. Each screen is generated on its own (DESKTOP, fresh, never edited in place): send **W1 style**, then **W1 frame** (signed-in screens only), then the screen's block from W2–W6.

### W1 style

```
All UI text in English. Only product, customer and company names stay in French. Do not add any feature, badge, number or menu item that is not in this prompt.

Create a brand-new screen from this description. Do not edit, patch or reuse any existing screen of the project.

Desktop web screen, 1440 px wide, of "Forever One", an ERP for small Tunisian businesses. Company: "Épicerie El Baraka", Sfax. Serious, calm, data-dense business software. No illustrations, no gradients, no emoji, no purple or violet.
Colours: page #F8FAFC, white cards with 1px #E2E8F0 border and no shadow, deep navy #0F294A for primary buttons and active states, sidebar midnight navy #0B192C, text #0F172A, secondary text #64748B.
Font: Inter everywhere, including every number (tabular figures). No monospaced font. Money is written "1 942.72 DT"; dates dd/MM/yyyy.
Status pills (dark text on a soft tint with a 1px border), use these exact colours: green (text #065F46, fill #ECFDF5, border #A7F3D0) = Paid, In stock, Active, Settled, Up to date; amber (text #92400E, fill #FFFBEB, border #FDE68A) = Unpaid, To pay, Low stock, never grey or blue; blue (text #1E40AF, fill #EFF6FF, border #BFDBFE) = Partially paid, Pending delivery; red (text #991B1B, fill #FEF2F2, border #FECACA) = Overdue, Out of stock, Late delivery.
Logo: a white infinity sign on a navy rounded square.
```

### W1 frame

```
Layout: fixed midnight navy left sidebar, 264 px. Top: the infinity logo, "Forever One", "Épicerie El Baraka". Then "Home"; section SALES: "Sales", "Customers"; section PURCHASING: "Purchases", "Suppliers"; section INVENTORY: "Stock", "Categories", "Warehouses", "Stock movements"; section INTELLIGENCE: "Insights", "AI Copilot", "Scanner"; section ADMINISTRATION: "Users", "Audit log". Bottom: "Mohamed Trabelsi", "Administrator", an EN | FR switch, "Logout". One outline icon per item; the current page is highlighted. The "AI Copilot" icon is a sparkle. All 13 items are always listed one under the other, never collapsed into their section names. Under "Forever One" write only "Épicerie El Baraka", without the city. The name and the role are on two lines.
White top bar: the page title exactly as given below (subtitle under it only when given), and on the far right a notification bell with a red count "6". Nothing else in the top bar: no account button, no avatar, no company name, no search.
```

---

## W2 — Web · batch 1: Login, Sign up, Home

### Login (no sidebar, no top bar)

```
Screen "Login". One centred card on the plain page background. Above the card: the infinity logo and "Forever One". In the card: title "Login", subtitle "Access your management space", "Email" field and "Password" field (with show/hide icon), both EMPTY, primary button "Sign in", then "No account yet? Create an account". Under the card: EN | FR switch and "ForeverSoftware © 2026". Nothing else.
```

### Create an account (no sidebar, no top bar)

```
Screen "Create an account". Same look as the login: plain page background, infinity logo and "Forever One" above one centred card, a back arrow at the top left of the page. In the card: title "Create an account", subtitle "Set up your company on Forever One". Section "YOUR COMPANY": "Company name", "City (optional)" (placeholder "e.g. Sfax"). Section "YOUR ACCOUNT": "Your name", "Email" (placeholder "e.g. name@company.tn"), "Phone (optional)" (placeholder "e.g. 74 123 456"), "Password", "Confirm password". Fields in two columns where they fit, all EMPTY. Note "You will be the administrator of this company". Primary button "Create my account", then "Already have an account? Sign in".
```

### Home (sidebar item "Home"; top bar title "Home")

```
Screen "Home", top to bottom:
1. Full-width soft red alert strip: warning icon, "6 alerts · 3 overdue payments · 1 out of stock · 1 low stock", "See all" on the right.
2. Small caps "TUESDAY 15 DECEMBER 2026", greeting "Good evening, Mohamed"; on the right a light "Copilot" button with a sparkle icon.
3. One row of actions: primary "New sale", then outlined "Scan", "New purchase", "New product", "Categories", "PDF report".
4. Wide card "Revenue": period switch 7D / 30D / 90D / 12M (30D selected), "3 793.28 DT", green pill "+8.8%", "vs previous 30 days (3 486.51 DT)", line chart from 16/11 to "Today" with a solid navy line and a dashed grey line for the previous period.
5. Four equal cards: "Cash position" +1 248.76 DT in green, "Net position", "To collect 2 854.11 DT", "To pay 1 605.35 DT" · "Overdue" 283.32 DT in red, "3 overdue payments" · "Stock value" 4 732.70 DT, "Products & categories", arrow · "To reorder" 2, "Low or out of stock", arrow.
6. Two cards side by side.
"Needs attention": Semoule fine 5 kg, "0 left · minimum 15", Out of stock · Concentré de tomate 800 g, "7 left · minimum 20", Low stock · Snack Chez Ali, "1 invoice overdue · 79.72 DT", Overdue · SOTUPRODIS Sfax, "expected 09/12/2026, 6 days late · 760.74 DT", Late delivery · link "See all (6)".
"Recent activity" with "View all": Café Majestic, Sale · 15/12/2026, +58.96 DT, Unpaid · Café Majestic, Sale · 15/12/2026, +166.70 DT, Unpaid · Restaurant Le Golfe, Sale · 14/12/2026, +117.81 DT, Unpaid · Supérette Ennour, Sale · 13/12/2026, +73.83 DT, Unpaid · Hôtel Les Oliviers, Sale · 12/12/2026, +150.55 DT, Unpaid.
```

---

## W3 — Web · batch 2: Sales, Invoice, Payment, New sale

### Sales

```
Screen "Sales", top bar title "Sales", subtitle "66 sales". Top right of the content: primary "New sale".
Four figure cards: Invoiced 7 392.15 DT · Paid 4 538.04 DT · To collect 2 854.11 DT · Overdue 283.32 DT (red).
Status tabs with counts: All 66 · Unpaid 22 · Partially paid 3 · Overdue 3 · Paid 38. Search "Search sales...", a date filter "All time".
Sortable table, columns: Customer, Date (sorted newest first), Balance, Total incl. VAT, Status. Rows: Café Majestic 15/12/2026 166.70 / 166.70 Unpaid (selected) · Café Majestic 15/12/2026 58.96 / 58.96 Unpaid · Restaurant Le Golfe 14/12/2026 117.81 / 117.81 Unpaid · Supérette Ennour 13/12/2026 73.83 / 73.83 Unpaid · Hôtel Les Oliviers 12/12/2026 150.55 / 150.55 Unpaid · Mongi Sassi 08/12/2026 — / 41.89 Paid · Restaurant El Bahja 03/12/2026 25.85 / 42.38 Partially paid · Restaurant Le Golfe 27/11/2026 164.61 / 164.61 Overdue. Footer "1–25 of 66" with previous and next. No invoice numbers in the table.
Detail panel on the right for the selected row: "FAC-2026-0066", Café Majestic, Unpaid, "Issued 15/12/2026 · Due 14/01/2027"; lines Semoule fine 5 kg × 7 — 96.60 DT, Yaourt nature (pack 8) × 6 — 31.20 DT, Lait demi-écrémé 1 L × 16 — 28.00 DT; Subtotal (excl. VAT) 155.80, VAT 10.90, Total incl. VAT 166.70, Paid 0.00, Balance 166.70 DT; buttons "Record a payment" (primary) and "Edit".
```

### Invoice

```
Screen "Invoice", opened from Sales (sidebar "Sales" highlighted). Top bar: back arrow and title "FAC-2026-0066".
Left, wide: a card with "Café Majestic", Unpaid pill, "Issued 15/12/2026 · Due 14/01/2027"; a card "LINE ITEMS" as a table (Product, Qty, Price excl. VAT, Total excl. VAT): Semoule fine 5 kg, 7, 13.80, 96.60 · Yaourt nature (pack 8), 6, 5.20, 31.20 · Lait demi-écrémé 1 L, 16, 1.75, 28.00.
Right: a card "TOTAL AMOUNT" 166.70 DT with an empty progress bar, "Paid 0.00 DT", "Balance 166.70 DT"; a card with Subtotal (excl. VAT) 155.80 DT, VAT 10.90 DT, Total incl. VAT 166.70 DT, Paid 0.00 DT, Balance 166.70 DT; buttons "Record payment" (primary) and "Edit".
```

### Payment

```
Screen "Payment" (sidebar "Sales" highlighted). Top bar: back arrow, title "Payment", subtitle "Restaurant Le Golfe · FAC-2026-0048". Two centred cards side by side.
Card 1 "BALANCE DUE" with an Overdue pill: "0 % settled", "0.00 / 164.61 DT", empty progress bar, Total 164.61 DT, Already paid 0.00 DT, Remaining due 164.61 DT in red.
Card 2 "Record a payment": "Amount" field showing 0.00 DT with link "Pay full amount"; "Payment method": Cash (selected), Bank transfer, Check; primary button "Record payment".
```

### New sale

```
Screen "New sale" (sidebar "Sales" highlighted). Top bar: × button and title "New sale". Form in centred cards, with a summary card on the right.
Card "INVOICE DETAILS": Customer "Café Majestic", "Owes 497.34 DT · limit 6 000.00 DT", "Change"; Warehouse "Dépôt Principal", "Change"; "Reference (optional)".
Card "ADD A PRODUCT": "Select a product", quantity, "Add", and "Scan barcode".
Card "LINES" (Product, Qty with − and +, Price, Total, delete icon): Huile d'olive extra vierge 5 L, "22 in stock", 2, 89.00, 178.00 · Concentré de tomate 800 g, warning "Only 7 in stock", 9, 4.90, 44.10.
Summary card: Subtotal (excl. VAT) 222.10 DT, VAT 42.20 DT, Total incl. VAT 264.30 DT, primary button "Confirm sale".
```

---

## W4 — Web · batch 3: Stock, Product details, New product, Categories, Warehouses, Stock movements

### Stock

```
Screen "Stock", top bar title "Stock", subtitle "17 products". Top right: primary "New product".
Four figure cards: Products 17 · Stock value 4 732.70 DT · Low stock 1 (amber) · Out of stock 1 (red).
Search "Search by name or code" with a scan icon. Category chips: All categories (selected), Boissons, Emballage, Épicerie sèche, Hygiène, Produits frais.
Sortable table, columns: Product (category under the name), Supplier, Stock (sorted lowest first), VAT, Margin, Price incl. VAT, Status. Rows: Semoule fine 5 kg, Épicerie sèche, SOTUPRODIS Sfax, 0, 7 %, 31 %, 14.77, Out of stock · Concentré de tomate 800 g, Épicerie sèche, SOTUPRODIS Sfax, 7, 19 %, 31 %, 5.83, Low stock (selected) · Huile d'olive extra vierge 5 L, Épicerie sèche, SOTUPRODIS Sfax, 22, 19 %, 30 %, 105.91, In stock · Yaourt nature (pack 8), Produits frais, Délice Danone Distribution, 22, 7 %, 27 %, 5.56, In stock · Harissa du Cap Bon 380 g, Épicerie sèche, SOTUPRODIS Sfax, 38, 19 %, 34 %, 3.81, In stock · Thé vert Sultan 250 g, Boissons, Société Tunisienne de Café, 60, 13 %, 41 %, 7.80, In stock. Footer "1–17 of 17". No product codes in the table.
Detail panel for the selected row: Concentré de tomate 800 g, Low stock, "7 left", "Minimum 20", amber bar; Price (incl. VAT) 5.83 DT, Default supplier SOTUPRODIS Sfax; buttons "Edit", "Record movement".
```

### Product details

```
Screen "Product details" (sidebar "Stock" highlighted). Top bar: back arrow, title "Product details", and a ⋮ menu button next to the bell.
Card: Concentré de tomate 800 g, Épicerie sèche, Low stock pill. Card: "7 left", "Minimum 20", amber bar.
Card "General information": Product code PRD-009, Barcode 6190001000009, Category Épicerie sèche, Default supplier SOTUPRODIS Sfax, Unit boîte, Purchase unit carton of 12.
Card "Pricing & VAT": Price (excl. VAT) 4.90 DT, Cost 3.40 DT, VAT rate 19 %, Price (incl. VAT) 5.83 DT, Margin 31 %.
Card "Stock history" as a table (Type, Quantity, Warehouse, Source, Date; Warehouse is "Dépôt Principal" on every row): Out 2, Dépôt Principal, Sale, 10/12/2026 · Out 14, Sale, 05/12/2026 · Out 14, Sale, 04/12/2026 · Out 14, Sale, 02/12/2026 · In 36, Purchase, 17/11/2026.
Buttons "Edit" and "Record movement" (primary).
```

### New product

```
Screen "New product" (sidebar "Stock" highlighted). Top bar: × button and title "New product". All fields EMPTY, in centred cards.
"General information": Name *, Reference (SKU) (placeholder "Automatic if left empty"), Barcode, Category ("Uncategorized"), Default supplier ("No supplier"), Description, switch "Product is active".
"Pricing & VAT": Price (excl. VAT), Cost, VAT rate 7 % / 13 % / 19 %.
"Units & packaging": Sale unit, Purchase unit, Units per purchase unit.
"Stock settings": Min threshold, Max threshold, Shelf location.
"Notes". Save bar with primary "Save".
```

### Categories

```
Screen "Categories", top bar title "Categories", subtitle "5 categories". Primary "New category". Search "Search categories...".
Table (Category with a coloured dot, Description, Products): Boissons (blue), "Cafés, thés, eaux et jus", 4 products · Emballage (navy), "Sacs, barquettes et cartons", 2 · Épicerie sèche (amber), "Huiles, semoules, pâtes et conserves", 7 · Hygiène (grey), "Savons et papiers", 2 · Produits frais (green), "Lait, yaourts et dérivés", 2.
```

### Warehouses

```
Screen "Warehouses", top bar title "Warehouses", subtitle "2 warehouses". Primary "New warehouse". Search "Search warehouses...", tabs All 2 · Active 2 · Inactive 0.
Table (Warehouse, Location, Manager, Products, Stock value, Status): Dépôt Principal, Sfax, Sonia Ben Amor, 17, 4 694.70 DT, Active · Dépôt Sakiet Ezzit, Sakiet Ezzit, Karim Jlassi, 1, 38.00 DT, Active.
```

### Stock movements

```
Screen "Stock movements", top bar title "Stock movements".
Left card, the form: "MOVEMENT TYPE" In (selected) / Out / Transfer / Correction; Product ("Select a product"), Warehouse ("Select a warehouse"), Quantity ("Enter quantity"), "Reason / notes (optional)", empty with no placeholder; primary button "Record movement". The four type options fit inside their control.
Right, wide: "Recent movements" table (Product, Type, Quantity, Warehouse, Source, Date; Type is plain text, not a pill; Warehouse is "Dépôt Principal" on every row): Pâtes spaghetti 500 g, Out, 29, Dépôt Principal, Sale, 15/12/2026 · Thé vert Sultan 250 g, In, 24, Purchase, 15/12/2026 · Café moulu Bondin 500 g, In, 36, Purchase, 15/12/2026 · Lait demi-écrémé 1 L, Out, 16, Sale, 15/12/2026 · Yaourt nature (pack 8), Out, 6, Sale, 15/12/2026 · Semoule fine 5 kg, Out, 7, Sale, 15/12/2026.
```

---

## W5 — Web · batch 4: Customers, Purchases, Suppliers

### Customers

```
Screen "Customers", top bar title "Customers", subtitle "7 customers". Primary "New customer".
Three figure cards: Customers 7 · Outstanding balance 2 854.11 DT (amber) · Over limit 0 (neutral, never red).
Search "Search by name, phone…", tabs All 7 · Unpaid 6 · Over limit 0 · Up to date 1.
Sortable table (Customer, Phone, Orders, Balance sorted highest first, Status): Hôtel Les Oliviers 74 225 000, 13, 1 018.46 DT, Unpaid · Supérette Ennour 74 371 600, 16, 553.14 DT, Unpaid · Restaurant Le Golfe 74 448 190, 8, 535.59 DT, Unpaid · Café Majestic 74 225 880, 8, 497.34 DT, Unpaid (selected) · Restaurant El Bahja 74 210 455, 7, 169.86 DT, Unpaid · Snack Chez Ali 25 118 740, 5, 79.72 DT, Unpaid · Mongi Sassi 98 443 217, 9, —, Up to date.
Detail panel: Café Majestic, "Last order: Today", Call / Message / Email / Edit, Outstanding balance 497.34 DT, Orders 8, Credit usage "497.34 DT of 6 000.00 DT".
COLOURS on this screen: every "Unpaid" pill is amber (text #92400E, fill #FFFBEB, border #FDE68A). The "Outstanding balance" figure is amber #92400E. "Up to date" is a green (text #065F46, fill #ECFDF5, border #A7F3D0) pill. Balances in the table and in the detail panel are normal text #0F172A. Nothing on this screen is red except the count on the notification bell.
```

### Customer details

```
Screen "Customer details" (sidebar "Customers" highlighted). Top bar: back arrow and title "Customer details".
Header card: initials CM, Café Majestic, "Last order: Today", buttons Call, Message, Email, Edit.
Cards: Outstanding balance 497.34 DT · Orders 8 · Credit usage "497.34 DT of 6 000.00 DT" with a bar.
"Purchases per month" bar chart: Nov 356.67 DT, Dec 371.73 DT.
"Recent invoices" table (Date, Total, Status): 15/12/2026 58.96 DT Unpaid · 15/12/2026 166.70 DT Unpaid · 09/12/2026 11.13 DT Unpaid · 05/12/2026 134.94 DT Unpaid · 11/11/2026 38.99 DT Overdue. Link "See all". No invoice numbers.
```

### New customer

```
Screen "New customer" (sidebar "Customers" highlighted). Top bar: × button and title "New customer". All fields EMPTY, centred cards.
"General information": switch Company (selected) / Individual, Name *, Contact person, Phone, Email, Address, Tax ID.
"Commercial information": Credit limit, Payment terms.
"Notes". Save bar with primary "Save".
```

### Purchases

```
Screen "Purchases", top bar title "Purchases", subtitle "11 purchases". Primary "New purchase".
Three figure cards: Purchased 7 807.11 DT · To pay 1 605.35 DT (amber) · Pending delivery 1 (blue).
Search "Search purchases...", tabs All 11 · Pending delivery 1 · To pay 3 · Paid 8.
Sortable table (Supplier, Date newest first, Balance, Total, Status): Société Tunisienne de Café 11/12/2026 444.77 / 444.77 To pay · Emballages du Sud 07/12/2026 399.84 / 399.84 To pay · SOTUPRODIS Sfax 06/12/2026 760.74 / 760.74 Late delivery · SOTUPRODIS Sfax 28/11/2026 — / 1 249.16 Paid · Délice Danone Distribution 26/11/2026 — / 207.21 Paid · Société Tunisienne de Café 19/11/2026 — / 555.96 Paid. Footer "1–11 of 11". No purchase numbers.
COLOURS on this screen: every "To pay" pill is amber (text #92400E, fill #FFFBEB, border #FDE68A), never blue. The "To pay" figure is amber #92400E, never red. "Pending delivery" is blue #1E40AF. "Paid" pills are green (text #065F46, fill #ECFDF5, border #A7F3D0). The only red item besides the bell count is the "Late delivery" pill. Amounts in the table are normal text #0F172A.
```

### New purchase

```
Screen "New purchase" (sidebar "Purchases" highlighted). Top bar: × button and title "New purchase". Centred cards with a summary card on the right.
"INVOICE DETAILS": Supplier "SOTUPRODIS Sfax", "Change"; Warehouse "Dépôt Principal", "Change"; "Reference (optional)"; Delivery switch "Received" / "Pending delivery" (selected); "Expected delivery" 18/12/2026.
"PRODUCTS" table (Product, Qty, Unit cost, Total, delete): Semoule fine 5 kg, 56, 9.50, 532.00 · Concentré de tomate 800 g, 72, 3.40, 244.80. Button "Add a product".
Summary: Subtotal (excl. VAT) 776.80 DT, VAT 83.75 DT, Total incl. VAT 860.55 DT, primary "Confirm purchase".
```

### Suppliers

```
Screen "Suppliers", top bar title "Suppliers", subtitle "4 suppliers". Primary "New supplier".
Two figure cards: Suppliers 4 · Amount owed 1 605.35 DT (amber). Search "Search suppliers...", tabs All 4 · To pay 3 · Settled 1.
Table (Supplier with contact person, Phone, Orders, Amount owed, Status): Délice Danone Distribution (Fatma Khelifi) 71 880 400, 2, —, Settled · Emballages du Sud (Nizar Bouzid) 74 295 118, 2, 399.84 DT, To pay · Société Tunisienne de Café (Hichem Gharbi) 71 234 510, 3, 444.77 DT, To pay · SOTUPRODIS Sfax (Anis Mahjoub) 74 612 330, 4, 760.74 DT, To pay. Amounts in normal text colour.
COLOURS on this screen: every "To pay" pill is amber (text #92400E, fill #FFFBEB, border #FDE68A). The "Amount owed" figure is amber #92400E. "Settled" pills are green (text #065F46, fill #ECFDF5, border #A7F3D0). Nothing on this screen is red except the count on the notification bell.
```

### Supplier details

```
Screen "Supplier details" (sidebar "Suppliers" highlighted). Top bar: back arrow and title "Supplier details".
Header card: initials SS, SOTUPRODIS Sfax, Anis Mahjoub, buttons Call, Email, Edit.
Cards: Amount owed 760.74 DT · Orders 4 · "Delivery reliability" 33% · 1 of 3 on time, with an amber bar.
"Commercial information": Payment terms 21 days, Lead time 3 days, Tax ID 3344556/C/M/000, Bank account (RIB) TN59 0800 1044 0000 4455 6677, Phone 74 612 330, Email anis.mahjoub@sotuprodis.tn, Address "Zone industrielle Poudrière, Sfax".
"Purchase history" table (Date, Total, Status): 06/12/2026 760.74 DT Late delivery · 28/11/2026 1 249.16 DT Paid · 12/11/2026 468.91 DT Paid · 24/10/2026 1 752.93 DT Paid.
COLOURS on this screen: write the big figure "760.74 DT" in the "Amount owed" card in amber #92400E (not black, not grey, not red). Fill the delivery reliability bar with amber #D97706 (not grey, not navy). "Late delivery" is a red (text #991B1B, fill #FEF2F2, border #FECACA) pill. "Paid" pills are green (text #065F46, fill #ECFDF5, border #A7F3D0).
```

---

## W6 — Web · batch 5: Notifications, Insights, AI Copilot, Scanner, Users, Audit log, My profile

### Notifications

```
Screen "Notifications" (no sidebar item highlighted). Top bar: back arrow, title "Notifications", subtitle "6 alerts".
Grouped lists with a count: "Out of stock" 1: Semoule fine 5 kg, "0 left · minimum 15" · "Low stock" 1: Concentré de tomate 800 g, "7 left · minimum 20" · "Overdue customer payments" 3: Snack Chez Ali, "12 days overdue", 79.72 DT; Café Majestic, "4 days overdue", 38.99 DT; Restaurant Le Golfe, "3 days overdue", 164.61 DT · "Late deliveries" 1: SOTUPRODIS Sfax, "expected 09/12/2026, 6 days late", 760.74 DT. Red or amber dot and a chevron on each row.
```

### Insights & forecasts

```
Screen "Insights & forecasts" (sidebar "Insights" highlighted). Top bar title "Insights & forecasts", subtitle "1 out of stock". Tabs Stock (selected), Dormant, Follow-ups.
Table (Product, Days of coverage, Daily sales, Stock, Min., To order, Status): Semoule fine 5 kg, 0, 1.36/day, 0, 15, +56, Out of stock · Concentré de tomate 800 g, 3, 2/day, 7, 20, +73, Low stock · Yaourt nature (pack 8), 13, 1.67/day, 22, 15, —, In stock · Harissa du Cap Bon 380 g, 15, 2.42/day, 38, 15, —, In stock · Jus d'orange Délice 1 L, 21, 2.07/day, 44, 15, —, In stock · Pâtes spaghetti 500 g, 24, 7.88/day, 190, 60, —, In stock. Only this tab is shown.
COLOURS on this screen: the "Low stock" pill on "Concentré de tomate 800 g" is AMBER: brown-orange text #92400E on a pale yellow fill #FFFBEB with a yellow border #FDE68A. It is NOT blue and NOT grey. There is nothing blue in the table. "Out of stock" pill: red (text #991B1B, fill #FEF2F2, border #FECACA). "In stock" pills: green (text #065F46, fill #ECFDF5, border #A7F3D0).
```

### AI Copilot

```
Screen "AI Copilot", top bar title "AI Copilot". A centred conversation column.
User bubble (navy, right): "Which customers owe me money?". Answer card with a sparkle icon: "6 customers owe you a total of 2 854.11 DT." and a two-column table: Hôtel Les Oliviers 1 018.46 DT · Supérette Ennour 553.14 DT · Restaurant Le Golfe 535.59 DT · Café Majestic 497.34 DT · Restaurant El Bahja 169.86 DT · Snack Chez Ali 79.72 DT. Time "15/12/2026 · 22:43".
At the bottom: suggestion chips "Which products risk running out?", "Which customers owe me money?", "Give me a summary of my activity"; field "Ask your question..." and a send button.
```

### Scan a document

```
Screen "Scan a document" (sidebar "Scanner" highlighted). Top bar title "Scan a document". One centred card: document-scan icon, "Photograph an invoice", "Amounts will be extracted automatically", two buttons of equal size "Camera" and "Gallery", a divider, three checked tips: "Place the invoice on a flat surface", "Use good lighting", "Make sure the total is visible".
```

### Users

```
Screen "Users", top bar title "Users", subtitle "3 users". Primary "New user". Search "Search users...", tabs All 3 · Active 3 · Inactive 0.
Table (User with email, Phone, Role, Last login, Status): Karim Jlassi, ventes@elbaraka.tn, 22 760 148, Sales rep, 14/12/2026, Active · Mohamed Trabelsi, admin@elbaraka.tn, 74 401 220, Administrator, 15/12/2026, Active · Sonia Ben Amor, stock@elbaraka.tn, 98 214 663, Stock manager, 15/12/2026, Active.
COLOURS on this screen: every "Active" pill has a very pale, soft green fill #ECFDF5, a thin border #A7F3D0 and dark green text #065F46. Never a bright or saturated green fill.
```

### Audit log

```
Screen "Audit log", top bar title "Audit log", subtitle "24 entries". Filter chips: All (selected), Sales, Purchases, Payments, Products, Stock, Customers, Suppliers, Users, AI, Documents, Logins, Reports.
Table (Action with icon, User, Details, Date and time): Sale created, ventes@elbaraka.tn, 58.96 DT, 15/12/2026 17:15 · Purchase received, stock@elbaraka.tn, —, 15/12/2026 10:31 · Signed in, admin@elbaraka.tn, —, 15/12/2026 08:40 · Sale created, ventes@elbaraka.tn, 166.70 DT, 15/12/2026 08:00 · Report generated, admin@elbaraka.tn, Director report, 14/12/2026 18:05 · Stock movement, stock@elbaraka.tn, Out · × 1, 13/12/2026 17:30. No IDs.
```

### My profile

```
Screen "My profile" (no sidebar item highlighted). Top bar: back arrow, title "My profile", and an edit (pencil) button next to the bell.
Centred column: initials MT, "Mohamed Trabelsi", admin@elbaraka.tn, pill "Administrator".
Card "General information": Email admin@elbaraka.tn, Phone 74 401 220, Company Épicerie El Baraka, Access rights 23 permissions.
Card "Account security": "Change password" with a chevron.
```

---

## W7 — Web · check after every batch

Check each new screen; do not edit in place. List wrong screens for the owner to delete and generate them again.

- English only, except product, customer and company names; nothing that is not in the prompt.
- Exact title; same sidebar (13 items in the order above); bell with "6"; no account button.
- Inter everywhere, no monospaced figures; navy design; infinity logo; no purple.
- Status colours as in W1; no IDs or codes in lists (product code only on Product details; invoice number only on Invoice, its panel and Payment).
- Figures equal to the prompt; Login and Create an account fields empty.
- Desktop only, one version of each screen, placed on the canvas in rows with its name.
