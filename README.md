# Shree Shankhnad CRM — Flutter web

Responsive CRM frontend for project/plot inventory, agent networks, customers, bookings, collections, commissions, rewards, reports and access control.

The authenticated sidebar follows the existing CRM's menu groups and user-right assignments returned by the API. Admin screens use the legacy CRM's charcoal navigation, blue active states, compact striped tables and light canvas, with responsive sizing for smaller screens.

## Run

Start the API from the sibling `shreeshanknad_api` directory, then run:

```bash
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8080/api --dart-define=API_TIMEOUT_SECONDS=30 --dart-define=API_CACHE_SECONDS=30
```

The production login accepts the existing CRM user ID or email. Demo credentials and preview access are removed. Provider owns the authenticated session and shared API state.

The first legacy-parity phase is implemented for Dashboard, Settings and Masters: staff balances and date-wise collection, password change, admin users, user rights, balance allocation, payment options, measurement units, project types, projects, ranks, expense heads and plot vacancy. The screens preserve the legacy fields and workflows in a responsive full-width UI.

The Agents phase consolidates the legacy Manage Agents, Direct Downline, Team List View and Team Tree View menus into one cached, paginated Manage Agents workspace. Manage Customers remains the second Agents menu and supports database-side customer-name and mobile searching.

The connected SQL database is currently exposed through the API in read-only verification mode. Add buttons are hidden while this mode is active.

The shared API client limits its in-memory GET cache to 128 entries, coalesces identical in-flight requests, and times out requests after 30 seconds by default. Change the timeout and cache duration with the API_TIMEOUT_SECONDS and API_CACHE_SECONDS Dart defines.

## Verify

```bash
flutter analyze
flutter test
flutter build web --release --dart-define=API_BASE_URL=https://your-api.example.com/api
```

See [docs/CRM_RESEARCH.md](docs/CRM_RESEARCH.md) for the legacy audit, module map, security decisions and migration sequence.
