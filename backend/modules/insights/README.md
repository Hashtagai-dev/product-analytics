# insights module

**Owns:** queries.

- One builder per insight kind in `packages/query` → SQL + params; validated input (zod) with the limits (the date range ≤ 2 years, the breakdown values ≤ 25, the funnel steps ≤ 20).
- **The funnel semantics** are defined by `examples/funnel.ts`; the SQL builder tests compare their output against it on generated data.
- **Cache:** the key = the hash(the normalized query, the project, the timezone); TTL by the range (the last 24 h: 1 min; older: 1 h).
- **Async:** the queries estimated > 5 s run in the worker; the client polls `GET /query/:id`.
