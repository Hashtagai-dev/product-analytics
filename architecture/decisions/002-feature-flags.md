# 002: Feature flags

**Status:** accepted

- **Definition** (`examples/flags.ts`):
  - a key;
  - active;
  - the **release groups** (conditions on the person properties or a cohort, plus the rollout
    %), first match wins;
  - optional **variants** with the weights (sum 100).
- **Hashing:**
  - `sha1("<flagKey>.<distinctId>")`, the first 15 hex digits / 16^15 → [0, 1);
  - the variant uses the salt `"<flagKey>.variant"`;
  - the same algorithm in every SDK — **shared test vectors** (id → the expected bucket) in
    `packages/flags-core/vectors.json` run in each SDK's CI.
- **Stickiness:**
  - by `distinct_id` by default;
  - the option "by person" (uses `person_id`, stays stable across identify);
  - the option "by group" (company) for B2B.
- **Evaluation:**
  - **server SDKs:** fetch the definitions every 30 s (an ETag), evaluate locally; if the
    definitions can't be fetched, keep the last known good; never default to "everything on";
  - **browser:** `POST /decide` with the distinct id + the properties → the decisions;
    bootstrapped from the server render when possible to avoid flicker;
  - the cohort conditions need the server (precomputed membership).
- **Events:** `$feature_flag_called` (flag, variant) sent once per session per flag — needed for
  the experiments.
- **Kill switch:** `active = false` takes effect within the cache TTL; the definitions endpoint
  can push via SSE for instant switches.
- **Audit:** every flag change versioned with who/when/diff.
