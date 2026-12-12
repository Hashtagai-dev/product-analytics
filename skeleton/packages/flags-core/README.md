# packages/flags-core

The one implementation of flag evaluation (the Blueprint's
`backend/modules/flags/examples/flags.ts`), plus `vectors.json`: thousands of
`{ flagKey, distinctId, expectedBucket, expectedVariant }` cases generated from it. Every SDK
(in any language) runs the vectors in CI so all of them agree.
