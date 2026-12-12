# apps/worker

The background job process (pg-boss by default). Same modules as the API, separate entrypoint.

**Jobs** (`src/jobs/`):
- `ingest.consume (enrich: geo from IP then drop IP, user agent, person lookup)`
- `persons.merge`
- `cohorts.recompute (hourly)`
- `insights.cache-refresh (dashboards)`
- `experiments.results`
- `privacy.delete-person`
- `exports (S3, warehouse)`

**Rules** (`guides/async-work.md`):
- Jobs are idempotent and receive ids, not whole objects.
- Retries with backoff, then a dead-letter state.
- No personal data in payloads or logs.
