# 001: Event storage and queries

**Status:** accepted

- **ClickHouse table `events`:**
  - columns `uuid`, `project_id`, `event`, `distinct_id`, `person_id`, `timestamp`,
    `properties` (JSON string, the hot properties materialized into columns), `person_properties`
    (snapshot at ingest), `$session_id`, `$current_url`, `$browser`, `$os`, `$country`;
  - `PARTITION BY toYYYYMM(timestamp)`, `ORDER BY (project_id, event, toDate(timestamp),
    cityHash64(distinct_id))`, `SAMPLE BY cityHash64(distinct_id)`.
- **Dedup:** `ReplacingMergeTree` on `uuid` (SDK-generated), so retries don't double count.
- **Query layer** (`packages/query`): each insight type → a builder producing parameterized SQL;
  every query has `project_id`, a date range, a timeout (60 s), a max result rows.
  - **Trends:** `count()` / `uniq(person_id)` grouped by an interval and the breakdown (top 25 +
    "other").
  - **Funnels:** `windowFunnel(window)(timestamp, event = 's1', event = 's2', …)` per person; the
    reference semantics in `examples/funnel.ts` (the in-order steps, the window from step 1,
    the best attempt) — the TypeScript version doubles as the test oracle for the SQL.
  - **Retention:** per the cohort start week, `retention(...)` arrays.
- **Caching:** the results keyed by the query hash + the data freshness; dashboards refreshed in
  the background; "Refresh" forces it.
- **Small scale:** the same builders target PostgreSQL (window functions) behind an interface.
