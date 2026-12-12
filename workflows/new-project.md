# Workflow: new project from this Blueprint

1. **Questionnaire** (`start/questionnaire.md`). Record the answers in
   `specs/000-foundation/spec.md`.
2. **Foundation:**
   - Pick the stack (`start/stack.md`).
   - Scaffold with the official generators.
   - Copy the skeleton READMEs (skill `folder-readmes`).
   - Set up lint, format, tests, CI and docker compose.
3. **Data:** migrations from `data/schema.sql`, plus a seed with realistic sample data.
4. **Slices, in order.** Each one is a spec, then tasks, then verification (`start/spec-driven.md`):
   1. Capture endpoint + JS SDK + events table + live events view.
   2. Trends with filters, breakdowns, date ranges; dashboards.
   3. Identify / persons / merge; person timeline.
   4. Funnels and retention.
   5. Feature flags (boolean, percentage, properties) + SDK local evaluation.
   6. Cohorts; flags targeting cohorts; multivariate flags.
   7. Experiments with results.
   8. Paths, privacy tooling, exports, server SDKs.
5. **Verify each slice:**
   - lint, test, build;
   - open every screen in its four states;
   - test permissions with a second user.
6. Then `launch-checklist.md`.
