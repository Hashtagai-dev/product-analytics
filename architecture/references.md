# References

What was studied to write this Blueprint, and what was taken. No code was copied.

| Source | Taken |
|---|---|
| [PostHog/posthog](https://github.com/PostHog/posthog) | Capture → Kafka → ClickHouse pipeline, distinct ids mapped to persons with merges on identify, insights (trends, funnels, retention, paths, stickiness), cohorts, feature flags with release conditions and hash-based rollout (SHA-1 of `key.distinct_id`), local evaluation in server SDKs, experiments |
| [Unleash](https://github.com/Unleash/unleash) | Activation strategies, gradual rollout stickiness, variants with a separate hash, SDKs caching definitions and working offline |
| [GrowthBook](https://github.com/growthbook/growthbook) | Experiment results with Bayesian statistics, sample ratio mismatch checks |
| [ClickHouse docs](https://clickhouse.com/docs) | MergeTree ordering, `windowFunnel`, `retention`, partitions and TTL |
