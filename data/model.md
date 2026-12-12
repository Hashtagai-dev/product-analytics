# Data model

```
PostgreSQL: organizations 1─* projects 1─* (persons 1─* person_distinct_ids) · insights · dashboards *─* insights · cohorts · feature_flags 1─* flag_versions · experiments
ClickHouse: events (append-only), person snapshots
```

| Entity | Key fields | Rules |
|---|---|---|
| **persons** | `project_id`, `uuid`, `properties` jsonb, `version`, `created_at` | Properties updated by `$set` / `$set_once` with versions |
| **person_distinct_ids** | `project_id`, `distinct_id`, `person_id` | A distinct id belongs to one person per project; merge moves ids |
| **feature_flags** | `project_id`, `key`, `active`, `filters` jsonb (groups, variants), `version` | Key unique per project; variant weights sum to 100 |
| **experiments** | `flag_id`, `metric` jsonb, `starts_at`, `ends_at`, `min_sample` | One running experiment per flag |
| **cohorts** | definition jsonb or static list; `last_computed_at`; membership table | |
| **events** (ClickHouse) | see `decisions/001` | Append-only; dedup by uuid |
