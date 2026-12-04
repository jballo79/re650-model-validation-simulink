> Historical teaching/design stage. Paths now use `models/`, `src/` and `scripts/`. For current measurement evidence see [VALIDATION.md](../../../VALIDATION.md).

# Royal Enfield 650: build and validation plan

Status: draft; no Simulink model or vehicle-data validation yet. 2026-11-29.
Physics and parameters: [system and architecture](re650-system-architecture.md).

## Learning checkpoints

The table below records the original staged development plan. Its status entries describe that historical checkpoint; current execution evidence is in [VERIFICATION.md](../../../VERIFICATION.md).

| Step | Deliverable | Explanation / evidence | Status |
|---|---|---|---|
| 1 | Sourced parameters and a simple physics proposal | Explain known, derived and assumed quantities | Prepared for review |
| 2 | Minimal force-to-speed Simulink model | Constant drive force -> net force -> 1/m -> Integrator -> speed; initial 40 km/h | Pending |
| 3 | Road resistance and drivetrain | Add air/rolling/grade resistance and torque-to-force gearing; expose rpm and forces | Pending |
| 4 | Initial simulations and verification | Check analytical cases and solver behaviour; label predictions as unvalidated | Pending |
| 5 | Recording import and quality review | Examine actual timestamps, signal definitions, gaps, units and manoeuvre | Awaiting real data |
| 6 | Comparison, calibration and held-out validation | Compare time histories and 40-80 duration; investigate differences | Pending |

The first force-to-speed model is an intermediate teaching step toward the
proposed physics, not a finished Interceptor model. The current complete SLX is under `models/`, with parameters embedded in each model workspace.
Use only MATLAB and Simulink initially; both are required for these models.
Build sequentially. A closed-loop controller and HIL deployment are outside
this experiment; closed-loop tests do not apply.

## Verification before vehicle comparison

These are proposed tests, not completed checks. Use behavioral Simulink tests
when implementing them; do not reimplement the block diagram as a MATLAB test.

| Case | Setup | Expected behaviour and proposed criterion |
|---|---|---|
| Free motion | No drive or resistance, initial 40 km/h | Constant speed; absolute drift < 1e-6 m/s over 10 s |
| Known force | 302 N drive, 302 kg, no road resistance | Acceleration 1 m/s^2; speed follows v0+t within 1e-4 m/s over 5 s |
| Balanced forces | Constant equal drive and resistance | Constant speed; drift < 1e-6 m/s over 10 s |
| Zero drive with road load | Start at 80 km/h, stop before leaving model's range | Speed decreases; never increases |
| Drive-power consistency | Locked driveline, positive speed | F_drive*v equals eta*T_engine*omega_engine within relative numerical tolerance 1e-6 |
| Solver convergence | Repeat nominal case with tighter tolerances and smaller max step | 40-80 duration changes by < 0.01 s and speed by < 0.01 km/h on common times |

Tolerances above test numerical implementation of smooth equations, not
physical agreement with a real motorcycle. Investigate failures before loosening
criteria. Nominal solver proposal: ode45, relative tolerance 1e-6, absolute
tolerance 1e-8, maximum step 0.01 s. Stop at 80 km/h with a finite-time guard.
These numerical choices can be revised with documented evidence.

## Recording information to retain

- Raw ESP32 log and actual per-signal timestamps, unmodified.
- Vehicle speed, engine rpm and throttle position if supported. Keep actual
  observed full-throttle values; an OBD percentage need not reach exactly 100.
- Some steady 40 km/h data before acceleration to identify the transition.
- Gear/clutch notes, rider posture, fuel level, estimated or measured total mass,
  tyre information, temperature, wind, road direction and approximate slope.

The logger remains a separate project. This step makes no firmware/hardware
changes and asserts no achieved sampling rate. Once a log exists, assess whether
its timing and speed resolution support the intended comparison.

## Real-data comparison

1. Inspect units, missing values, duplicate/nonmonotonic timestamps and actual
   intervals for each signal. Never silently fill long gaps.
2. Identify third-gear, clutch-engaged segments using notes and rpm/speed
   consistency. That ratio is only evidence of an engaged gear, not proof of it.
3. Set simulation initial speed from the selected segment. Align time by a
   documented acceleration/throttle event; do not stretch simulated time to fit.
4. Evaluate simulated speed at measured speed timestamps in their common
   interval. The measured trace stays a reference, not a prescribed plant speed.
5. Report speed RMSE, mean error, maximum absolute error and 40-80 elapsed-time
   difference. Threshold crossings need interpolation and uncertainty reporting;
   do not extrapolate if a run does not cover the thresholds.
6. Keep parameters fixed for a baseline comparison. If tuning is needed, use
   designated calibration runs and freeze parameters before testing separate runs.

Physical pass/fail limits are deliberately undecided until logging resolution,
timing uncertainty and repeatability are known. Agree limits before evaluating
held-out runs. A single run can demonstrate comparison or calibration but
does not establish general vehicle-model validity.

## Sensitivity and limitations

Before attributing a mismatch to engine torque, vary uncertain mass, effective
rolling radius, torque, efficiency, CdA, rolling coefficient, wind and grade.
Exploratory ranges must be labelled assumptions, not confidence bounds.
In v1, torque and efficiency appear as a product and cannot be independently
identified from speed alone. A short acceleration also cannot uniquely identify
torque, road slope, drag and rolling losses. Use independent information where
possible and report unresolved ambiguity.

No simulated acceleration time has been generated at this checkpoint.
