# Security and privacy model

The baseline is in `guides/security.md`.

## Keys

| Key | Where | Can |
|---|---|---|
| Project key (`phc_…`) | Public, in the browser | Capture events, read flag decisions for one id |
| Personal API key | Secret, server-side | Query, manage, flag definitions for local evaluation |
| Flags secure key | Server SDKs | Fetch all flag definitions (they may contain targeting rules → not public) |

## Ingestion abuse

- Rate limits per project key and IP; the maximum event size (32 KB) and batch (1 MB).
- Drop events with timestamps > 1 h in the future; clamp the old ones (or flag them).
- The billing/quota per project: over quota → `429` with `Retry-After`; the SDK backs off.

## Privacy

- **IP:** used for the geo lookup in the capture service, then discarded (a setting to keep the
  truncated /24).
- **Consent:** the SDK starts in `opt_out` mode when configured; no cookies until consent;
  `persistence: memory` mode.
- **Respect** Do Not Track / Global Privacy Control when enabled.
- **Property scrubbing:**
  - the SDK never captures input values by default;
  - the URL query params in a denylist (`token`, `email`, `password`) are removed.
- **Deletion:** delete a person → their distinct ids, properties, events
  (`ALTER TABLE … DELETE` in batches in ClickHouse, or mark and filter), the recordings;
  the audit entry kept without personal data.
- **Data residency:** the project region (EU/US) chosen at creation; data never leaves it.

## App access

- Members per project with viewer/editor/admin.
- Dashboards shareable by a public link (read-only, revocable, no person-level data).
