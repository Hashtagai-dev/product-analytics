# Endpoints

| Area | Method & path | Auth | Notes |
|---|---|---|---|
| Capture | `POST /e` (single) · `POST /batch` (`{ api_key, batch: [...] }`) | Project key | `200 { status: 1 }` fast; validation errors per event logged, not returned (SDKs don't retry bad events) |
| Decide | `POST /decide` (`{ api_key, distinct_id, person_properties? }`) → `{ featureFlags: { key: true \| "variant" } }` | Project key | Cached; no definitions leaked |
| Flag definitions | `GET /api/flags/definitions` (ETag; SSE `?stream=1`) | Flags secure key | For local evaluation |
| Insights | `POST /api/projects/:id/query` (`{ kind: "trends" \| "funnel" \| "retention" \| "paths", ... }`) · `GET/POST/PATCH /insights` | API key / session | `202` + poll for long queries |
| Dashboards | `GET/POST/PATCH /dashboards` · `POST /dashboards/:id/share` | | |
| Persons | `GET /persons?search=` · `GET /persons/:id` (+ events timeline) · `DELETE /persons/:id` (`?delete_events=true`) | | Deletion async with status |
| Cohorts | `GET/POST/PATCH /cohorts` · `GET /cohorts/:id/persons` | | |
| Flags | `GET/POST/PATCH/DELETE /flags` · `GET /flags/:id/versions` · `POST /flags/:id/evaluate` (debug: `{ distinct_id, properties }` → result + reason) | | |
| Experiments | `GET/POST/PATCH /experiments` · `POST /experiments/:id/launch\|end` · `GET /experiments/:id/results` | | |
| Events | `GET /events?event=&after=` · `GET /event-definitions` · `GET /property-definitions` | | |
