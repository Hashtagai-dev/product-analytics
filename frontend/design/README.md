# Design

The tokens and general rules are in `guides/frontend.md`. This product's specifics:

- **A query builder** that reads like a sentence: "Show **unique people** who did
  **Signed up**, where **country** is **Portugal**, broken down by **plan**, over the **last 30
  days**". Each bold part is a pill that opens a picker with search.
- **Charts:**
  - the categorical palette in a fixed order (the series keep their colour when others are
    hidden);
  - the comparison periods dashed;
  - the incomplete periods (today) drawn dotted with a note.
- **Flags:**
  - the status toggle with a confirmation for production;
  - the rollout shown as "10 % of people where plan = Pro";
  - a big clear kill switch.
- **Experiments:** avoid false certainty — show the intervals, "probability to be best", and a
  "not enough data" state instead of early winners.
