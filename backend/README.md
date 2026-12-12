# backend/

**Read when:** building capture, the API, the worker or an SDK.

```
apps/capture/        parse, validate, enrich (geo then drop IP, UA), produce to Kafka
apps/worker/src/
├── ingest/          person lookup (identify / $set), write events, definitions
├── persons/         merge, deletion
├── cohorts/         recompute membership
└── experiments/     results job
apps/api/src/modules/
├── insights/        query builders (packages/query), cache, async queries
├── flags/           CRUD, versions, definitions endpoint, decide
├── experiments/  cohorts/  dashboards/  persons/  privacy/
packages/flags-core/ the evaluation (examples/flags.ts) + test vectors used by every SDK
```

## Examples (the hard parts; type-checked and tested)

| File | Shows |
|---|---|
| `modules/flags/examples/flags.ts` | Deterministic, stable rollouts with SHA-1 buckets; release groups; variants with a separate salt; reasons for debugging |
| `modules/insights/examples/funnel.ts` | Ordered funnels per person within a window, best attempt, step conversion and median time |
| `../data/schema.sql` | `identify` with person merge, flag versioning, one running experiment per flag, variants locked while running, weights summing to 100 |
