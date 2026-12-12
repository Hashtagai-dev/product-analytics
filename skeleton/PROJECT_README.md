# <Product name>

<One sentence: which product is measured and which decisions the data must support.>

## Run locally

```bash
pnpm install
docker compose -f infra/docker-compose.yml up -d
pnpm db:migrate && pnpm db:seed
pnpm dev
```

## Map

| Folder | What it is |
|---|---|
| `apps/web` | Analytics app |
| `apps/capture` | Event ingestion |
| `apps/api` | Queries, flags, metadata |
| `apps/worker` | Consumers and jobs |
| `packages/sdk-js` | Browser SDK |
| `packages/flags-core` | Shared flag evaluation |
| `specs/` | What we build and why |

Each folder has its own README. Read it before changing that folder.

## Rules

- Capture never breaks the host app.
- Events are append-only.
- Flags evaluated deterministically, cached locally.
- Every query bounded.
- Privacy by default; per-person deletion.
- Pages compose components. Every screen has loading, empty, error and content states.
