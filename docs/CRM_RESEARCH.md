# Legacy CRM research and replacement map

This document records the read-only review of `ssrealestate.world/manager` performed on 30 September 2026. No live records were created, edited, deleted, approved, or exported during the review.

## Legacy modules observed

- Dashboard: office/staff cash balances and date-wise cash/other collection.
- Settings: password change, admin users, granular user rights, user balance allocation.
- Masters: payment options, measurement units, project types, projects, ranks, expense heads, plot vacancy.
- Agents: agent register, sponsor/downline relationships, team list, team tree, customers.
- Transactions: bookings, advance payments, instalments, withdrawals, expenses, plot holds, development and maintenance receipts, fund/cash submission, file charges, final sales, receipt edits, plot changes, booking merges, ownership transfers, pending amounts, and TDS.
- Reports: agents, receipts, allotments, balances, daily collection, fund requests, plot business, KYC, cash, file charges, commission statements, customers, rewards, dues, withdrawals, project dues, and TDS.

## Observed data model

- Projects contain project type, measurement unit and plot inventory.
- Plots move through available, hold, booked and sold states.
- Agents have a code, sponsor, rank and recursively nested downline.
- Customers are assigned to agents and carry KYC and booking/payment history.
- A booking links customer, agent, project and plot, then produces receipts and instalment activity.
- Commission flows from realised/approved collection through the booking agent's sponsor chain according to rank rules.
- Rewards/ranking depend on team business, direct business and time period.

## Replacement decisions

- Passwords are PBKDF2-hashed and never returned by the API. The legacy agent list visibly exposed passwords; this is intentionally not reproduced.
- Role-based permissions support super admin, manager, finance, sales manager and agent profiles.
- Agent data is scoped to the signed-in agent's recursive downline.
- Deletes are soft deletes and every mutation creates an audit entry.
- Commission generation is idempotent for a booking and uses only approved receipts.
- PDF is designed for readable summaries; CSV is the full-data export format.
- The Flutter UI is responsive and uses one consistent data-entry and reporting language instead of the legacy page-by-page WebForms interaction.

## Frontend form architecture

- Phase one reproduces the observed Dashboard, Settings and Masters workflows with live API-backed data while retaining the replacement CRM's responsive visual system.
- The Agents phase uses two sidebar entries only: Manage Agents contains the directory, add/edit form, direct downline, paged team list and expandable team tree; Manage Customers contains the searchable paged customer register.
- Provider owns login/session state, and each phase-one page owns only its request, filtering and form state.
- The sidebar restores the legacy Dashboard, Settings, Masters, Agents, Transactions and Reports groups and their original menu labels.
- The menu is loaded from the API's legacy `Menu_Master`/`User_Rights` navigation response after login, with a role-based fallback when the endpoint is unavailable.
- Each legacy menu routes into the redesigned responsive screen or grouped workflow form, so navigation remains familiar without reproducing the old WebForms appearance.
- Shared field definitions live in `lib/src/forms/legacy_form_catalog.dart`, while validation and field types live in `lib/src/forms/form_schema.dart`.
- Project, plot, agent, customer, booking, payment and expense fields follow the connected SQL Server mappings.
- Mobile update, plot hold, development/maintenance receipt, receipt correction, final sale, block-to-sold, plot change, booking merge, name transfer, file charge, fund transfer, office cash, balance allocation, withdrawal, pending amount and TDS forms are grouped into focused workspaces instead of separate sidebar entries.
- Plot value (`size × rate`) and booking instalment amount (`remaining balance ÷ instalments`) are calculated in the form UI before submission.

## Migration sequence

1. Export and clean projects, plot inventory, ranks and payment masters.
2. Import agents in sponsor-first order, then validate the team tree.
3. Import customers with agent ownership and KYC status.
4. Import bookings, receipts, instalments, expenses and fund movements.
5. Reconcile plot status and office/user cash ledgers.
6. Run legacy and replacement commission statements in parallel for a closed period.
7. Obtain finance sign-off before enabling payouts or retiring the legacy CRM.

The API now reads the connected legacy SQL Server in real time; its JSON adapter remains for isolated tests. Production SQL writes stay disabled until resource-specific transactions are validated against a staging copy and backups. Completing Agents, Transactions and Reports still requires the remaining workflow recordings, commission-policy approval and user acceptance testing.
