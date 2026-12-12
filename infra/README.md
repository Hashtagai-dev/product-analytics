# infra/

General rules are in `guides/deploy.md`.

| Process | Notes |
|---|---|
| `capture` | Stateless, behind a CDN/load balancer on its own domain (`i.example.com`, less blocked than `analytics.`); autoscaled |
| `kafka` / `redpanda` | Topics: `events` (partitioned by `project_id + distinct_id`), `events_dlq` |
| `worker` | Ingest consumers (scaled by partitions), jobs |
| `clickhouse` | Replicated in production; TTL per project retention; backups to S3 |
| `api` · `web` | |
| `postgres` · `redis` | Metadata and caches |

- **Local:** `docker compose` with redpanda, clickhouse, postgres, redis; a seed script that
  generates a month of realistic events.
- **Monitoring:** the capture rate and errors, the consumer lag (alert > 5 min), the query p95,
  the ClickHouse disk.
- **The flags availability matters more than the analytics:** the definitions endpoint
  cached at the CDN (with a secret key → `private`, so use regional caches), the SDKs keep the
  last known good.
