# Web layout (Stitch "Forever One Web") — plan, 16/12/2026

Branch `ui-redesign` in both repos, never merged into `main`. Visual reference: `docs/design_export/web_screens/`. The owner's request (steps 1–7 and fixes 1–6) is the specification.

## Approach
- **One switch.** `AppShellScope.desktop` is true from `AppBreakpoints.desktop` = 1024 px. Everything new hangs off it; below it the existing widgets run unchanged.
- **Same app.** Desktop views reuse the existing providers, actions, dialogs, permissions and routes. Only layout widgets are added (`lib/shared/widgets/web/`).
- **One frame.** `WebSidebar` (264 px, fixed) and one top bar. `AppPageHeader`, `AppDetailTopBar` and `AppMainTopBar` all draw that bar on desktop.
- **Sidebar on every page.** Detail pages and forms are pushed inside the shell on desktop (`screenNavigator`), not on the root navigator. A sidebar tap closes pushed pages first.
- **Lists.** `AppDataTable` gets a desktop skin (figure cards, tab/search card, table card, pagination) over its existing search, sort, paging and side panel.

## Reviews (run by hand in autoplan order; the full pipeline does not run in this session)
| Lens | Decision |
|---|---|
| CEO | Auto-decided: build all 27 screens plus the undesigned ones with the shared kit → the owner asked for every step without stopping. |
| Design | Auto-decided: Stitch for layout, the app's tokens for colour and type → one status-colour set on phone and web. Fixes 1–5 override the mock-ups. |
| Design | Auto-decided: no collapsible groups or icon rail on desktop → the design and fix 1 show one fixed sidebar. The rail stays between 840 and 1023 px. |
| Eng | Auto-decided: 840–1023 px keeps today's layout → the request changes wide screens "from about 1024 px" only. |
| Eng | Auto-decided: restyle `AppDataTable` instead of writing a second table → one search/sort/paging logic. |
| DX | Auto-decided: desktop screenshots come from widget tests fed with real API data → no password can be typed in the browser. |
