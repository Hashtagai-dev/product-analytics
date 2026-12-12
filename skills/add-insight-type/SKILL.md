---
name: add-insight-type
description: Add an insight type or a metric to the product analytics tool (e.g. stickiness, lifecycle, sum/avg of a property, session duration) - define the semantics with a TypeScript reference, build the SQL in packages/query, compare against the reference on generated data, add the chart and table, cache and limits.
---

# Add an insight type

1. **Semantics first:** write exactly what is counted, per person or per event, how the time
   buckets and the timezones work, what happens with the merged persons. Write a small
   TypeScript reference implementation (like `funnel.ts`).
2. **Query builder** in `packages/query/<kind>.ts`: validated input → parameterized SQL
   (ClickHouse and, if supported, PostgreSQL); `project_id` and the date range always in the
   `WHERE`.
3. **Equivalence tests:** generate events (seeded), run the SQL and the TypeScript reference,
   compare.
4. **Limits and cost:** the maximum range, sampling for the very large projects, async above
   the threshold.
5. **UI:** the type tab, the settings, the chart (`dataviz` rules), the table, the empty/error
   states.
6. **Cache key** includes all the new settings.
