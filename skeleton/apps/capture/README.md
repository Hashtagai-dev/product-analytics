# apps/capture

Ingestion only: parse (gzip, base64, JSON), validate (size, required fields, timestamp sanity),
check the project key and quota, enrich (geo from IP → drop IP, parse UA), produce to Kafka,
return `200` immediately. No database access on the hot path except a cached key lookup.
