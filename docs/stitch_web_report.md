# Stitch web screens — final report, 16/12/2026

Project "Forever One Web". **Finished: 27 of 27 screens are on the canvas.** The canvas holds 34 frames: the 27 screens to keep and 7 old ones to delete. No app code changed.

## Delete these 7 (by name on the canvas)

Keep the frame with the "v2" name; delete the one **without** "v2".

| Row | Delete | Keep | What is wrong with the old one | Where it is |
|---|---|---|---|---|
| 1 | B1-3 Home | B1-3 Home v2 | grey-blue status pills | just left of Home v2 |
| 2 | B2-4 New sale | B2-4 New sale v2 | sidebar collapsed to section names | end of row |
| 3 | B3-2 Product details | B3-2 Product details v2 | empty warehouses | end of row |
| 3 | B3-6 Stock movements | B3-6 Stock movements v2 | empty warehouses, invented placeholder | end of row |
| 4 | B4-1 Customers | B4-1 Customers v2 | red "Unpaid" pills and balance (see note) | end of row |
| 4 | B4-4 Purchases | B4-4 Purchases v2 | blue "To pay" pills, red figure | end of row |
| 4 | B4-6 Suppliers | B4-6 Suppliers v2 | red "To pay" pills and Amount owed | end of row |

Note: on the first retry Stitch said it had recoloured the old B4-1 Customers instead of creating a new screen, but the stored screen was unchanged. It may or may not look amber on your canvas; delete it either way.

## Screens to keep (27)

| Row | Screens |
|---|---|
| 1 | B1-1 Login · B1-2 Create an account · B1-3 Home v2 |
| 2 | B2-1 Sales · B2-2 Invoice · B2-3 Payment · B2-4 New sale v2 |
| 3 | B3-1 Stock · B3-2 Product details v2 · B3-3 New product · B3-4 Categories · B3-5 Warehouses · B3-6 Stock movements v2 |
| 4 | B4-1 Customers v2 · B4-2 Customer details · B4-3 New customer · B4-4 Purchases v2 · B4-5 New purchase · B4-6 Suppliers v2 · B4-7 Supplier details |
| 5 | B5-1 Notifications · B5-2 Insights & forecasts · B5-3 AI Copilot · B5-4 Scan a document · B5-5 Users · B5-6 Audit log · B5-7 My profile |

## Hidden B4-7 Supplier details
No Supplier details screen was on the canvas, so it was generated again. Stitch's screen list only shows screens placed on the canvas, so an unplaced copy from the interrupted request cannot be seen or ruled out. If one exists, it is not visible and needs no action.

## Colour retries
B4-7 Supplier details, B5-2 Insights and B5-5 Users each needed a second generation (grey instead of amber, blue "Low stock", bright green "Active"). The rejected versions were never placed on the canvas. The prompts in `docs/stitch_prompts.md` now carry the hex colours for these screens and for Customers, Purchases and Suppliers.

## Small points (not worth a new screen)
- B3-2 v2: In/Out shown as green/red pills.
- B3-6 v2: "Correction" touches the edge of its control.
- B4-5: added a placeholder "e.g. BL-2026-041".
- B4-6 v2: the subtitle sits beside the title instead of under it.
- B5-5: the selected "All 3" tab is light instead of navy.
- B5-3: the answer table has column headers "Customer" and "Amount".
- Sales, Invoice, Payment, Home (old) show "Épicerie El Baraka · Sfax" in the sidebar; later screens do not.
- The sidebar varies slightly between screens (user block, EN | FR position, AI Copilot icon on a few). On tall pages it stops before the bottom.
- Tables show only the rows written in the prompt; the Home chart line shape is made up by Stitch.
