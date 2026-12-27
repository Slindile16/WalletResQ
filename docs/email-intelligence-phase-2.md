# Phase 2 — Email Intelligence

## Agreed delivery sequence
1. Discovery entry points: optional Gmail read-only connection, forwarding receipts, and manual paste/import.
2. Parse messages into reviewable subscription events.
3. Confirm or correct extracted details before creating or updating a subscription.
4. Reconcile duplicate receipts and plan changes while preserving event history.
5. Feed confirmed subscriptions into monthly commitment and renewal views.

All discovery methods are optional and may be used together. Bank-account access is out of scope.

## First implementation slice
A deterministic local Dart parser extracts known providers, subject labels, amounts, currencies, billing cadence, renewal dates and event categories. It calculates a confidence score and marks incomplete results for review. It never silently creates or changes a subscription.

## Security and backend decisions required before Gmail sync
- Use OAuth 2.0 authorization-code flow with PKCE and minimum Gmail read-only scope gmail.readonly. Never request send or modify scopes.
- Perform token exchange and storage server-side; never embed OAuth client secrets in Flutter.
- Decide whether Appwrite Functions host sync jobs and encrypted token handling, and define database collections and per-user permissions for parsed events and subscriptions.
- Define incremental sync, pagination, rate limits, retention, disconnect and deletion.
- Verify ownership of any forwarding address before accepting forwarded email.
- Process raw bodies transiently where possible and persist only the minimum necessary data.

## Limitations
This first parser is heuristic, supports common English wording and a limited provider/domain list, does not connect to Gmail and does not persist to Appwrite. Unknown or low-confidence results must remain review-only.
