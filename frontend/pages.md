# Screens

Every screen lists its components (`guides/components.md`) and its states.

| Route | Components | Loading | Empty | Error |
|---|---|---|---|---|
| `/insights/new` · `/insights/:id` | `InsightTypeTabs` (Trends, Funnels, Retention, Paths), `SeriesEditor` (events/actions with math: total, unique people, sum of property), `FilterBar` → `PropertyFilter`, `BreakdownPicker`, `DateRangePicker` + `IntervalSelect`, `InsightChart`, `InsightTable`, `SaveInsightButton`, `AddToDashboard` | First load chart skeleton; re-query keeps the old result dimmed + progress bar | "No events match — check the filters" with a link to live events | Query timeout → "Narrow the date range" suggestion |
| Funnel view | `FunnelBars` (each step: count, conversion from start and previous, median time; drop-off clickable → those persons), `FunnelSettings` (window, order) | Skeleton | — | — |
| `/dashboards/:id` | `DashboardGrid` (drag/resize) → `InsightCard` (chart + last refresh), `DashboardFilters` (date range overrides), `ShareDialog` | Card skeletons; cards load independently | "Add an insight" | Card-level errors |
| `/events` | `LiveEventsTable` (event, person, URL, time; expandable properties), `EventFilter` | Skeleton rows | "Install the snippet" with copyable code per framework | — |
| `/persons/:id` | `PersonHeader` (ids, first seen, location), `PropertiesTable`, `EventTimeline` (virtual list), `CohortList`, `FlagsForPerson` (with reasons), `DeletePersonButton` | Skeleton | — | — |
| `/flags` · `/flags/:key` | `FlagTable` (key, status toggle, rollout summary, last changed), `FlagEditor`: `ReleaseGroupEditor` → `ConditionRow` + `RolloutSlider`, `VariantEditor` (weights must total 100), `FlagTester` (distinct id + properties → result + reason), `FlagHistory` (versions diff), `CodeSnippets` | Skeleton | "Create your first flag" | Weights ≠ 100 inline; locked variants during experiment explained |
| `/experiments/:id` | `ExperimentHeader` (status, dates), `VariantResults` (conversion, credible interval, probability to be best), `ResultsOverTime`, `HealthChecks` (sample ratio mismatch), `EndExperimentDialog` | Skeleton | "Not enough data yet (n of N)" progress | — |

**Rules:**
- **Numbers** formatted per locale; the percentages with one decimal; the sample sizes always
  shown next to the rates.
- **Charts** follow the `dataviz` method: one axis; the series colours by the entity (stable
  when filtering); the tooltips; a table view toggle.
