# apps/api

NestJS API.
- `src/modules/<module>/`: controller, service, repository, DTOs, specs and a README.
- `src/shared/`: db, config (validated env), errors (Problem Details), guards, jobs, logging.

**Modules:** `auth`, `projects`, `capture (ingest)`, `events (definitions)`, `persons`, `insights (query)`, `dashboards`, `cohorts`, `flags`, `experiments`, `exports`, `privacy (deletion)`. Each is described in the Blueprint's `backend/modules/<name>/README.md`.

**Rules:**
- Controllers are thin. Services hold the use cases. Repositories hold the queries.
- Modules call each other's services, never their tables.
- Every route checks permissions on the server.
