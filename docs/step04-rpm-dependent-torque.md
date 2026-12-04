> Historical teaching/design stage. Paths now use `models/`, `src/` and `scripts/`. For current measurement evidence see [VALIDATION.md](VALIDATION.md).

# Step 4: provisional rpm-dependent full-throttle torque

Status: fourth saved learning checkpoint, 2026-11-29. This is a model-building
step; the broader verification programme in the initial plan is still pending.
At this teaching stage the manoeuvre had not yet been recorded. Neither this model nor its predecessor
is validated against the user's motorcycle.

## What was built

RE650_Step04_TorqueCurve.slx is a separate copy of the saved Step 3 model.
The constant engine torque was replaced with Full_throttle_engine:

```text
Engine rpm -> Saturation -> 1-D Lookup Table -> Engine torque (Nm)
```

Simulated speed already determines engine rpm through the locked third-gear
driveline. Rpm now determines torque, which determines wheel drive force.
The loop passes through the speed Integrator, so it is not an algebraic loop.
Road resistance, mass, gearing, radius and 0.90 drive efficiency retain their
Step 3 values. No rotating inertia or throttle-response delay was added.

## Evidence and assumptions

- [Cycle World, 2022 INT650 dyno test](https://www.cycleworld.com/story/bikes/royal-enfield-int650-dyno-test-2022/)
  provides an approximate low-rpm/peak trend: about 34 lb-ft at 2500 rpm and
  37.35 lb-ft at 5100 rpm. This is a different bike and a rear-wheel dyno source.
- [Royal Enfield UK technical sheet](https://www.royalenfield.com/content/dam/open-pdf/royal-enfield-interceptor_650-techincal-specifications-uk-english.pdf)
  gives a rated engine reference of 52.3 Nm at 5150 rpm; exact applicability
  to the user's 2021 market variant remains unconfirmed.

Only the donor's dimensionless low/peak ratio is retained:

```text
low/peak ratio = 34 / 37.35
constructed low-rpm engine torque = 52.3 * (34 / 37.35) = 47.6091 Nm
```

The high-rpm node is placed at the manufacturer-reference rpm, shifting the
donor peak position by 50 rpm. Linear interpolation is assumed between the
two constructed nodes. This is a sparse approximation, NOT a digitized complete
curve or a measured engine map. Source differences, approximate readings,
interpolation and normalization introduce uncertainty that has not been quantified.
An rpm-dependent structure alone does not establish improved prediction accuracy.

The raw rear-wheel torque values are not fed into the engine-side drivetrain.
The constructed table has an assumed engine-side basis; the existing 0.90
efficiency is applied once. We have not independently identified engine torque
and drivetrain loss. No K&N filter gain is assumed.

## Lookup behaviour

| Engine rpm | Model torque |
|---:|---:|
| Below 2500 | Hold 47.6091 Nm |
| 2500 | 47.6091 Nm |
| Between 2500 and 5150 | Linear interpolation |
| 5150 | 52.3 Nm |
| Above 5150 | Hold 52.3 Nm |

For the interpolation interval:

```text
T(n) = T1 + (n - n1)/(n2 - n1) * (T2 - T1)
```

The Saturation block clamps rpm to the interval before the lookup. Its limits
are TorqueMap.minimumRpm and TorqueMap.maximumRpm. Endpoint holding is a
numerical boundary policy, not a claim about actual torque outside this range.
At the nominal 40 km/h initial condition, about 2465 rpm is slightly below
the first node, so torque is initially held at the low-rpm endpoint.

This model remains limited to the intended 40-80 km/h, third-gear manoeuvre.
Do not use the clipped curve to predict idle, launches, high-rpm power or redline.

## Parameters, blocks and code

- `royal_enfield_torque_curve.m` constructs the curve and records its provenance.
- `TorqueMap`, saved inside the new model workspace, contains the curve snapshot.
  Editing the function will not automatically update that snapshot.
- The existing `RE.engineTorque_Nm = 45` field is retained from Step 3 but is
  no longer the nominal engine input in Step 4.
- Block SID 39: Full_throttle_engine; input rpm, output engine-side torque.
- Block SID 45: Limit_to_curve_range; endpoint clamp.
- Block SID 46: Full_load_torque_lookup; table TorqueMap.engineTorque_Nm,
  breakpoints TorqueMap.rpm, linear interpolation, clipped extrapolation.
- Block SID 44: Engine_torque_scope; displays nominal simulated torque.
- `run_step04_demo.m` temporarily overrides the table with constant 45 Nm,
  then runs the nominal curve last. It prints a comparison and can return logs.
  It does not change the saved model or read vehicle data.
- `plot_step04_torque_curve.m` opens a single-axis figure showing the saved
  model's curve, its constructed nodes and the previous 45 Nm assumption.
  It leaves the figure open and does not export files by itself.

## Actual run results

| Quantity | Initial: 40 km/h | Final: 80 km/h |
|---|---:|---:|
| Model engine torque | 47.609 Nm | 51.909 Nm |
| Drive force | 995.31 N | 1085.21 N |
| Acceleration | 2.998 m/s^2 | 2.845 m/s^2 |

Nominal time to 80 km/h: 3.774067 simulated seconds. The temporary constant
45 Nm lookup gives 4.255794 s, matching the previous model's nominal elapsed
time to the displayed precision. The nominal curve was restored after the
temporary override, confirmed by reading the saved-in-model TorqueMap values.

The shorter time results from the higher assumed torque across the operating
range. It is not evidence that the real motorcycle accelerates faster than our
previous prediction. Do not tune the curve to published roll-on times and then
present those same times as independent validation.

Structure checks passed after correcting the initial Saturation lower-limit
assignment order. Lookup parameters and both limits were read back. The model
ran successfully; all three new MATLAB functions passed Code Analyzer with
no issues. Broader numerical, energy and real-data checks remain to be done.

## New files and inspection

Files now under `models/examples/`, `src/`, `scripts/`, and `docs/images/`: RE650_Step04_TorqueCurve.slx, royal_enfield_torque_curve.m,
run_step04_demo.m, plot_step04_torque_curve.m, RE650_Step04_TorqueCurve.png,
RE650_Step04_EngineSubsystem.png and RE650_Step04_TorqueCurvePlot.png.
This document is the new documentation file. Earlier saved source files were
not overwritten. Simulink also generates cache files. Existing loaded models
are left open, including any unsaved session changes.

With the project open, run `run_step04_demo` to repeat the comparison.
After the model is loaded, run `plot_step04_torque_curve` to view its curve.

Pause before the next major addition: rotating inertia. Values for those
inertias still need evidence or explicit treatment as uncertain assumptions.
