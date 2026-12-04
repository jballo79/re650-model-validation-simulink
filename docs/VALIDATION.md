# Comparison method and evidence limits

## Measured inputs

Three original recording triplets are bundled: O0009/OR0009/OM0009, O0017/OR0017/OM0017, and O0020/OR0020/OM0020. The calculation reads the decoded `O` CSVs; raw `OR` frames and `OM` session metadata remain available for inspection. The nine files are unchanged copies, covered by `data/recordings/SHA256.json`.

The rider reports third gear, full-throttle attempts, approximately 85 kg rider/equipment, outside temperature 5°C, a damp and uneven road, and approximately zero slope. Total mass, gradient, wind, loaded radius and speed calibration were not measured. These conditions are context, not independently verified parameter values.

O0017 and O0020 provide the primary 40–75 km/h comparisons because their acquired throttle values remain near the observed high plateau. O0009 reaches 78 km/h and has variable throttle, so it remains a secondary case. The approximate 95.294% OBD throttle plateau is not a calibrated mechanical full-throttle percentage.

## Processing

1. Read the original comma-delimited, decimal-point CSVs. Select successful speed, RPM, throttle and load responses; reject nonfinite or nonincreasing timestamps.
2. Use `reply_elapsed_ms`, falling back to `elapsed_ms` only when reply time is absent. This is the ESP32's timestamp, not a synchronized ECU measurement clock.
3. Find the first upward 40 km/h crossing by linear interpolation between adjacent speed samples. Subtract that crossing time so all pulls start at `t = 0`. There is no time stretching or endpoint matching.
4. Identify 75 km/h and each recording's target crossing (78 for O0009, 80 for the others). Calculate elapsed times and source-sampling brackets.
5. Simulate the unchanged nominal model. Interpolate the simulation at original acquired measurement times to calculate speed/RPM residuals. Do not turn dense interpolated CSV copies into additional evidence.
6. Save a frozen model copy, SHA-256, actual model-workspace parameters, metrics, MAT data, figures and report in a new dated result folder. Verify source hashes and parameters remain unchanged.

Speed is integer km/h and sampled roughly five times per second. Interpolated crossing estimates give a consistent alignment convention but do not recover unobserved acceleration. Sampling whiskers show the possible intervals between source samples; they are not statistical confidence intervals and omit ECU delay, sensor calibration and other systematic errors.

## Plots and interpretation

| Plot | Question it addresses |
|---|---|
| Speed vs time | Does the nominal model follow the measured acceleration after the common 40 km/h crossing? |
| RPM vs speed | Are fixed ratio and rolling-radius assumptions consistent with the recorded kinematics? |
| Accumulated time deficit | Where does the model begin to fall behind as speed increases? |
| Speed-band times | Which broad speed intervals differ without taking a noisy numerical acceleration derivative? |
| Speed residual at original samples | How large and systematic is the prediction error? |
| 40–75 timing brackets | How do run-to-run variation and sampling resolution compare with the discrepancy? |
| Inertia cases | How sensitive is the prediction to the illustrative rotating-mass choice? |

The nominal model predicts 3.507 s for 40–75, versus 3.100 s and 3.267 s in the primary runs: about 0.407 s and 0.240 s slower. Its 40–80 prediction is 4.024 s versus 3.533 s and 3.746 s. Throttle release near the end makes 40–80 a qualified endpoint; emphasize 40–75 for the initial comparison.

This small dataset demonstrates a discrepancy, not a unique cause. Torque, mass, radius/speed scaling, efficiency, drag, wind and grade can compensate for one another. There is no declared acceptance tolerance and no model-validation pass. Software tests establish implementation consistency, not physical accuracy.

## Sensible next work

Check speed against an independent reference, weigh the complete test configuration, record wind/gradient and tyre conditions, and obtain repeated runs in both directions. Keep calibration runs separate from independent validation runs. Establish tolerances appropriate to the intended use before tuning parameters. A measured torque curve or a justified parameter sensitivity study would then be more defensible than fitting multiple unknowns to these two primary pulls.
