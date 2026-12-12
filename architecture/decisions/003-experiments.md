# 003: Experiments

**Status:** accepted

- **An experiment** = a multivariate flag (`control` + one or more variants) + a **goal metric**
  (a funnel conversion or a trend count/mean) + secondary metrics + the start/end.
- **Exposure:**
  - only people with a `$feature_flag_called` for the flag count;
  - the metric events after their first exposure.
- **Statistics:**
  - Bayesian (a Beta-Binomial for conversions, a Gaussian for the means) → "probability to be
    best" and the credible intervals;
  - no early stopping prompts until the minimum sample size (computed from the baseline and
    the minimum detectable effect at creation).
- **Health checks:**
  - **sample ratio mismatch** (chi-square on the exposures vs the weights; p < 0.001 → a
    warning);
  - the flag changed while running → a warning;
  - the variant weights locked while running.
- **Results job:** hourly; stored as snapshots for the history chart.
- **Ending:** pick the winner → the flag rolled out at 100 % to the winner (or the code
  removed); the experiment archived with the results.
