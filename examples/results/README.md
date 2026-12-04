# Saved example results

These figures and metrics are generated from the supplied model and original recordings, using the nominal parameters. They let a reader inspect the project without MATLAB. They are a preliminary comparison, not a validation acceptance result.

- [Speed comparison](speed_comparison.png)
- [RPM versus speed](rpm_vs_speed.png)
- [Accumulated time deficit](01_time_deficit.png)
- [Time in speed bands](02_speed_band_times.png)
- [Speed prediction error](03_speed_error.png)
- [40–75 timing and source-sampling brackets](04_40to75_timing_bounds.png)
- [Illustrative rotating-inertia cases](inertia_comparison.png)
- [Numerical metrics](validation_metrics.csv)
- [Threshold timing diagnostics](threshold_diagnostics.csv)

Run `run_project` to generate fresh PNG/FIG/MAT/CSV results and a report under `results/<timestamp>/`. Editable figures and full MAT data are generated locally rather than bundled here. Sampling brackets are not confidence intervals. The 0/20/40 kg inertia examples are assumptions, not estimated uncertainty limits.

Generated on 2026-12-03 with MATLAB/Simulink R2026b. See the [generated comparison report](VALIDATION_REPORT.md).
