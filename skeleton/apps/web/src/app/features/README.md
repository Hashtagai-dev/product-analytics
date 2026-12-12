# features/

| Folder | Routes | Owns |
|---|---|---|
| `insights/` | `/insights/:id` | Trends, funnels, retention, paths |
| `dashboards/` | `/dashboards/:id` | Saved insights |
| `events/` | `/events` | Live event stream and definitions |
| `persons/` | `/persons/:id` | One person's properties and timeline |
| `cohorts/` | `/cohorts` | Groups of people |
| `flags/` | `/flags/:key` | Feature flags |
| `experiments/` | `/experiments/:id` | A/B tests |
| `settings/` | `/settings/*` | Project, keys, privacy, members |

Each feature has:
- `<feature>.routes.ts`;
- `pages/` (routed screens: data + four states);
- `components/` (presentational);
- `<feature>.service.ts`.

A feature never imports another feature.
