# RE650 validation baseline comparison

No calibration or plant-parameter changes were made.
The main comparison uses original acquired speed/RPM samples over 40–75 km/h.
Measured CSVs are read for analysis; no measured SDI run is created or reimported.

| Recording | Role | Measured 40–75 | Simulation 40–75 | Measured 40–target | Simulation 40–target |
|---|---|---:|---:|---:|---:|
| O0009 | SECONDARY partial / variable throttle | 3.115 s | 3.507 s | 3.215 s (to 78) | 3.816 s |
| O0017 | PRIMARY 40–75; 40–80 endpoint qualified | 3.100 s | 3.507 s | 3.533 s (to 80) | 4.024 s |
| O0020 | PRIMARY 40–75; 40–80 endpoint qualified | 3.267 s | 3.507 s | 3.746 s (to 80) | 4.024 s |

## How to interpret the results

- O0017 and O0020 are primary candidates when the acquired throttle samples remain within one percentage point of their observed high plateau and speed coverage has no gaps above 0.5 s.
- These are descriptive data-quality screens. They do not prove calibrated full throttle, true vehicle speed or a validation pass.
- O0009 is secondary: it reaches 78 rather than 80 and has variable throttle. Its 40–75 metrics are shown but excluded from primary calibration claims.
- 40–80 is retained as a separate endpoint metric. A release bracket identifies the last high-throttle and next low-throttle samples; its overlap with the endpoint is flagged.
- The sampling-only timing bounds in validation_metrics.csv use the source samples bracketing the crossings. They are not confidence intervals and omit ECU latency, clock bias and speed calibration error.
- Speed RMSE is evaluated at original speed sample times. RPMTimeRMSE also includes the acceleration-timing difference; RPMKinematicRMSE checks RPM against measured speed separately.
- Calculated load is a condition check only. No engine-torque value is inferred from load_pct or throttle_pct.
- The roughly 5 Hz speed samples are integer km/h. The dense plotting exports are deliberately not used as independent measurements.
- Pre/post context is displayed but not scored against a plant that starts at 40 and stops at 80.
- A match after tuning on one run would be calibration. Independent validation must use another run under matched known conditions.

## Reproduce

Open RE650_Acceleration.slx with no unsaved changes. Open run_re650_validation.m and press Run, or call results = run_re650_validation.
Every execution creates a new dated result folder. Existing recordings, earlier results and measured SDI runs are preserved.
The baseline folder contains a saved-diagram snapshot and the actual parameter snapshot; validation_results.mat contains the comparison data.
Speed/RPM figures are saved as editable .fig files and PNG previews, and are left open in MATLAB.

Status: preliminary baseline comparison; no pass/fail tolerance has been chosen and no model-validity claim is made.
