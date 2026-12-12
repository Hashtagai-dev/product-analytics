# persons module

**Owns:** `persons`, `person_distinct_ids`.

- **`identify(anonymousId, userId)`:** `identify` in `data/schema.sql` — creates, links or merges. Merges are rare but must be serialized per project (the row locks in the function).
- **`$set` / `$set_once`** on events: update the properties with a version (the latest timestamp wins for `$set`; the first for `$set_once`).
- **Events keep `distinct_id`;** queries map to `person_id` through the mapping (ClickHouse: a dictionary or a join table with overrides) so the merges apply to the history.
- **Never merge two identified users** automatically (`identify` with two different user ids → refuse and log), to avoid joining strangers on shared devices.
