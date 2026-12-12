# skeleton/

The folder tree of the **project you will create**, with the README of each folder at the same
path (`skeleton/apps/api/README.md` → `apps/api/README.md`). `PROJECT_README.md` becomes the
root `README.md`. Skill: `folder-readmes`.

The default stack is shown. For other stacks, keep the same folders and rules
(`start/stack.md` maps them).

```
<project>/
├── README.md                    ← PROJECT_README.md
├── apps/
│   ├── web/                     Angular 20+ (the analytics app)
│   │   └── src/app/
│   │       ├── core/  layout/  shared/ui/   (shared/ui/chart, date-range, property-filter, breakdown-picker)
│   │       └── features/        auth, insights (trends, funnels, retention, paths), dashboards, events, persons, cohorts, flags, experiments, settings
│   ├── capture/                 tiny ingestion service (validate, enrich, produce to the queue)
│   ├── api/                     NestJS (queries, flags, metadata)
│   ├── flags-edge/              (optional) flag evaluation close to users
│   └── worker/                  ingestion consumer, person merges, cohorts, exports, deletions
├── packages/
│   ├── sdk-js/                  browser SDK (capture, identify, flags)
│   ├── sdk-node/                server SDK (local flag evaluation)
│   ├── flags-core/              the shared evaluation logic (examples/flags.ts) used by every SDK
│   ├── query/                   insight → SQL builders
│   └── shared/
├── e2e/
├── infra/
└── specs/
```
