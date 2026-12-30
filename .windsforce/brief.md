---
project: Shree Shankhnad CRM Flutter Client
root: Shree-Shankhnad-CRM-FLUTTER-main
remote: none
created: 2026-12-15
updated: 2026-12-15
---

# Shree Shankhnad CRM Flutter Client: Project Brief

## Product
Flutter Web CRM client replacing the client's legacy real-estate CRM UI and consuming the paired Node.js API.
- **Type:** Internal CRM/admin client
- **Users:** Admin, manager, finance, sales manager, staff, agents, and customers
- **Core flows:** sign-in; role-based navigation; masters and inventory; agent/customer directories; booking and payment forms; legacy approvals; reports.
- **Reference:** supplied 9.6-minute screen recording and SQL exports (data files are references and must not be executed).

## Load
| Metric | Average | Peak | 12-month | Source |
|---|---:|---:|---:|---|
| Concurrent users | 10 | 50 | 75 | temporary assumption pending owner confirmation |
| API requests/sec | 2 | 20 | 30 | assumption, shared with API brief |
| Rows per page | 25 | 100 max target | 100 | existing API caps at 200; tune by measured layout/query needs |

### Assumptions
- Keep Flutter Web and current API contract. Preserve legacy grouped navigation and field workflows while making layout responsive.
- Prefer paginated tables, bounded cache, request timeout, and skeleton loading; keep stale data visible during refresh where safe.

### Capacity math
The client should issue about 10 RPS at the assumed 50 concurrent users (50 × 6 actions/min × 2 requests/action ÷ 60); plan for 20 RPS peak and 60 RPS 3× headroom. No realtime sockets are confirmed.

## Stack
| Layer | Choice | ADR |
|---|---|---|
| Frontend | Flutter Web, Dart, Provider | 001 |
| Backend | Paired Node.js API | 001 |
| API data cache | In-memory bounded GET cache in `ApiClient` | 001 |
| Hosting | Existing web deployment unconfirmed | 001 |

## Architecture
Provider owns the session. `ApiClient` owns bearer auth, GET cache, request coalescing, CRUD, and report download. Pages use API calls and local form state. The legacy recording guides grouping, visual tone, and workflow fields.

### Deliberately not built yet → triggers
- Persistent offline cache: defer until offline behavior and device data-retention needs are defined.
- Realtime updates: defer until the API offers authenticated realtime events.

## Constraints
- **Budget:** unknown · **Compliance:** customer PII/KYC/bank data must remain private · **Regions:** likely India, unconfirmed · **Availability:** unknown · **Timeline:** parity work requested · **Team:** unknown.

## Open questions
- Confirm expected concurrency and production web origin/API latency targets.
- Confirm whether all legacy menu routes are in scope for this delivery or can be phased.
