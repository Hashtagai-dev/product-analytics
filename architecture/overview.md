# Overview

```
 sdk-js / sdk-node ──batch──► capture (validate, project key, size limits, enrich geo, drop IP) ──► Kafka "events"
                                                                                                   │
 worker: person lookup / merge (Postgres) → events table (ClickHouse) ◄────────────────────────────┘
 app ──► api: insight definition → packages/query → SQL → ClickHouse → cached result → chart
 sdk ──► GET /flags/definitions (cached, ETag) → flags-core.evaluate locally → $feature_flag_called events
```

## Concepts

| Concept | Meaning |
|---|---|
| **Event** | Something that happened: name, `distinct_id`, timestamp, properties |
| **Distinct id / person** | Ids (anonymous cookie id, user id) map to one **person**; `identify` links them; merging moves the old id to the person |
| **Insight** | A saved query (trend, funnel, retention, paths) with filters, breakdown, date range |
| **Cohort** | A set of persons by behaviour ("did X in the last 30 days") or properties; static or dynamic |
| **Feature flag** | A key with release groups (conditions + rollout %) and optional variants |
| **Experiment** | A multivariate flag + a goal metric + a running period + results |
