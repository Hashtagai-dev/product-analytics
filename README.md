# Blueprint: product-analytics

A tool to understand how people use a product and to release features safely:
- **capture:** a small JavaScript snippet and server SDKs send **events** (`signed_up`,
  `clicked_buy`) with properties; automatic page views and clicks (optional);
- **people:** anonymous visitors become **identified users** when they log in; their earlier
  events stay attached (person merge);
- **insights:** **trends** (how many, over time, broken down), **funnels** (where people drop
  off), **retention** (do they come back), **paths**, **stickiness**;
- **cohorts** (groups of people by behaviour or properties) and **dashboards** to share;
- **feature flags:** turn features on for some people (percentage, country, plan, cohort),
  with the same answer every time for the same person; **kill switches**;
- **experiments (A/B tests):** variants, a goal metric, results with confidence;
- privacy: consent, IP anonymisation, data deletion per person.

> **You are the agent.** Read `start/how-to-work.md` once. It says how to read this Blueprint
> without wasting tokens, what you may decide alone and how to verify.

## Start here

| The request is… | Read, in this order |
|---|---|
| **A new analytics product** | `start/questionnaire.md` (ask) → `start/spec-driven.md` → `start/stack.md` → `architecture/` → `skeleton/README.md` → `data/` → `api/` → `backend/` → `frontend/` |
| Feature flags | `architecture/decisions/002-feature-flags.md` → `backend/modules/flags/examples/flags.ts` |
| Funnels and queries | `architecture/decisions/001-event-storage.md` → `backend/modules/insights/examples/funnel.ts` |
| Anonymous → identified users | `backend/modules/persons/README.md` |
| Experiments | `architecture/decisions/003-experiments.md` |
| Privacy | `architecture/security.md` |

Always read `architecture/overview.md` and `architecture/anti-patterns.md` first.

## Map

```
product-analytics/
├── start/          how to work · questionnaire · stack choices · spec-driven process
├── architecture/   overview · anti-patterns · security · references · decisions/
├── data/           data model + PostgreSQL schema
├── api/            endpoints · real-time
├── backend/        module structure · one README per module · examples of the hard parts
├── frontend/       screens with their components and states · design
├── infra/          processes, environments, deploy
├── skeleton/       the folder tree of the project you will create, with a README per folder
├── guides/         shared engineering guides (UI states, queues, data fetching, components…)
├── skills/         tasks the agent can run (installed into .claude/skills)
└── workflows/      new project · launch checklist
```

## Non-negotiable rules

1. **Capture never breaks the customer's app:** SDKs batch, retry, drop silently on failure, and never block rendering.
2. **Events are immutable and append-only;** corrections are new events or person-level changes, never edits of history.
3. **Flag evaluation is deterministic and local:** the same user gets the same answer on every SDK, and SDKs cache the definitions so a platform outage doesn't change behaviour.
4. **Percentage rollouts only grow the set:** users who had a flag at 10 % keep it at 20 %.
5. **Queries are bounded:** a date range, a sample or a limit on every insight; heavy queries run async.
6. **Privacy by default:** no IPs stored raw, respect Do Not Track/consent, delete a person everywhere on request.
7. **Every screen has loading, empty, error and content states** (`guides/ui-states.md`).
8. **Componentize every screen and write human-readable code** (`guides/components.md`):
   - a page composes;
   - repeated items and named UI concepts are components;
   - full names, small functions, no clever one-liners.
9. **If no stack is requested**, use the defaults in `start/stack.md`.
