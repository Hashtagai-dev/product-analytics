# Anti-patterns

| Don't | Why it breaks | Do instead |
|---|---|---|
| Rollout by `random() < 0.1` | Users flip every request | Hash `flagKey.distinctId` (`flags.ts`) |
| The same hash for rollout and variant | Variant split correlates with who is in the rollout | Separate salts |
| Changing variant weights mid-experiment | Users switch variant; the results are invalid | Freeze while running; a new experiment to change |
| Funnels counting events, not people | One person repeating a step inflates it | Per person, in order, within the window (`funnel.ts`) |
| Storing raw IPs "just in case" | Personal data liability | Geo-enrich then drop; or a salted daily hash |
| Synchronous capture inserts into the database | A slow database = lost events and slow sites | Queue first; return `200` fast |
| Peeking at experiment results daily and stopping at the first "significant" | False positives | A fixed sample size or a sequential/Bayesian method (`decisions/003`) |
| One giant `InsightPage` | Unreadable | `InsightPage` composes `InsightTypeTabs`, `SeriesEditor`, `FilterBar` → `PropertyFilter`, `BreakdownPicker`, `DateRangePicker`, `InsightChart`, `InsightTable`, `SaveToDashboard` |
| A spinner while a query runs | Slow-feeling | The previous result stays visible (dimmed) with a progress bar; the first load: a chart skeleton |
