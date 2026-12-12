# Stack: what can be used, and when

## Default: capture service + Kafka + ClickHouse, NestJS API, PostgreSQL for metadata

| Part | Choice | Notes |
|---|---|---|
| App | **Angular 20+** | Charts: ECharts; query builder components |
| Capture | Small **Node** (Fastify) or **Go** service | Validate, enrich, produce; stateless and horizontally scaled |
| Queue | **Kafka** / **Redpanda** | Decouples capture from storage; replay |
| Events | **ClickHouse** (MergeTree, partitioned by month, ordered by `(project_id, event, timestamp)`) | Funnels with `windowFunnel`, retention with arrays |
| Metadata | **PostgreSQL 16** | Projects, users, dashboards, flags, cohorts definitions, persons mapping |
| Flags | Shared core library (`packages/flags-core`) + definitions cached in SDKs, refreshed every 30 s | |
| Cache | Redis | Insight results, flag definitions |

## Small scale track

Under ~10 M events/month: PostgreSQL only (events partitioned by month, BRIN on timestamp),
no Kafka (insert in batches from the capture service). Keep the query layer behind
`packages/query` so ClickHouse can replace it later.

## Track B: Next.js

Next.js 15+ for the app. Same backend.

## Other options

| Option | Notes |
|---|---|
| Self-host PostHog | When you just need the product |
| Unleash / GrowthBook | Flags/experiments only |
| Plausible / Umami | Simple, cookieless web analytics (see the `web-analytics` Blueprint) |

## Not recommended

| Option | Why |
|---|---|
| Events in a regular OLTP table with no partitioning at scale | Funnels over months become minutes |
| Calling the API to evaluate a flag on every request | Latency and an outage turns features off; evaluate locally |
| `Math.random()` for rollouts | Users flip between variants |
