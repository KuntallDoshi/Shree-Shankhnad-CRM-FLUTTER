# ADR-001: Preserve Flutter client and legacy navigation

- **Status:** Accepted
- **Date:** 2026-12-15

## Context
The client asked for parity with the working legacy CRM. The supplied screen recording shows grouped menus, dense tables, compact entry forms, and legacy module names. The current Flutter app uses Provider and a shared `ApiClient`.

## Decision
Keep Flutter Web, Provider, and the paired API. Restore legacy visual cues and one-to-one workflows where the supplied schema supports them; retain responsive behavior, explicit loading/empty/error states, and role-based menu data from the API.

## Alternatives considered
- **Rebuild as React:** rejected because the user explicitly selected Flutter.
- **Keep only grouped modern workspaces:** rejected for legacy menu parity, though shared implementation components can remain.

## Consequences
- **Good:** current deployment and user investment remain usable while matching the familiar CRM.
- **Cost / trade-off:** large legacy forms and reports need staged parity checks; unavailable legacy workflow details remain explicit gaps.
- **Revisit when:** the client changes the platform target or provides additional workflow recordings.
