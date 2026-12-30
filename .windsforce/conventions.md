# Shree Shankhnad CRM Flutter: Engineering Conventions

## Folder layout
- `lib/src/api_client.dart`: API transport, auth, cache, and error decoding.
- `lib/src/state/`: Provider-owned session state.
- `lib/src/pages/`: role-specific screens and report workspaces.
- `lib/src/forms/`: legacy form definitions and reusable field schema.

## Data layer
- Route all HTTP through `ApiClient`; pages do not create their own clients.
- Keep API resource, route, and query parameter names aligned with the Node API.
- Use bounded pages, exact query keys, request timeouts, and invalidate client cache after successful writes and logout.
- Don't persist KYC, bank, or customer data to local storage without an explicit retention requirement.

## UI conventions
- Match the legacy CRM's grouped sidebar, table-first admin pages, breadcrumbs, and compact forms while keeping mobile responsiveness and accessible labels.
- Every async view has loading, empty, error, and loaded states. Use skeletons shaped like the content, not a spinner for full-page loads.
- Keep existing role-specific access from API navigation and permissions; hiding a control is not authorization.

## Errors and validation
- Display normalized API error messages; keep field validation client-side and enforce it again in the API.
- Format dates and currency consistently with the API's ISO dates and numeric money values.

## Performance
- Design for assumed 20 RPS and 60 RPS 3× headroom pending real traffic metrics.
- Keep list pages paginated, debounce search, prevent duplicate requests, and cap in-memory GET cache entries.
