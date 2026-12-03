> Historical teaching/design stage. Paths now use `models/`, `src/` and `scripts/`. For current measurement evidence see [VALIDATION.md](VALIDATION.md).

# Step 3: third-gear drivetrain and road resistance

Completed 2026-11-29. This document records the current implementation.
The Step 1 specification and plan remain historical drafts; Step 2 remains
an unchanged teaching checkpoint. At this historical stage no target drive recording was available. Bundled recordings are now compared by the current validation scripts.

## Files added in this step

| File at project root, unless stated otherwise | Purpose |
|---|---|
| RE650_Step03_Longitudinal.slx | New model, including its own RE parameter snapshot |
| run_step03_demo.m | Run model, print summary and optionally return simulation logs |
| RE650_Step03_Longitudinal.png | Main model diagram |
| RE650_Step03_Drivetrain.png | Diagram inside the drivetrain subsystem |
| RE650_Step03_RoadResistance.png | Diagram inside the road-load subsystem |
| docs/step03-drivetrain-and-resistance.md | This explanation and run record |

The earlier parameter function, Step 2 files, initial specification documents
and matlab.toml were not edited. Simulink may generate additional cache files.

## What changed in the physics

The 302 N teaching constant is replaced by a calculation from assumed engine
torque. The locked clutch and stock third-gear reduction remain fixed.

```text
Engine torque: 45 Nm (assumption, not a measured full-load curve)
Overall reduction: 2.051 * 1.429 * 2.533 = approximately 7.4239
Wheel torque: engine torque * overall reduction * 0.90 efficiency
Drive force: wheel torque / 0.3196 m rolling radius = about 940.77 N
```

Double-click Third_gear_drivetrain to see each reduction as an individual Gain.
The reduction multiplies torque; wheel rotational speed is reduced. The 0.90
efficiency models a combined loss, rather than adding another drivetrain loss
force elsewhere. Wheel radius converts rotational torque in Nm into force in N.

The Road_resistance subsystem adds three forces:

```text
v_air = simulated_speed_mps + headwind_mps
F_air = 0.5 * air_density * drag_area * v_air * abs(v_air)
F_rolling = rolling_coefficient * total_mass * gravity * cos(grade)
F_grade = total_mass * gravity * sin(grade)
Resistance_N = F_air + F_rolling + F_grade
```

The Abs and Product blocks preserve the drag direction if relative wind changes
sign. With the current forward motion and no wind, this reduces to speed squared.
Headwind is positive; uphill grade is positive and in radians. Rolling resistance
is a forward-motion approximation. Do not use this model at standstill or in reverse.

At the main model level, net force is drive force minus total resistance.
Dividing by mass gives acceleration. The Integrator starts at 40/3.6 m/s and
calculates speed. That simulated speed feeds back into air resistance, making
the speed trace nonlinear even though engine torque is constant.

Speed is converted to km/h for display. A separate Gain calculates engine rpm
from simulated wheel speed and overall gearing, assuming no clutch or tyre slip.
Rpm is a diagnostic output in this version; it does not yet change engine torque.

A Hit Crossing block detects reaching 80/3.6 m/s and triggers Stop Simulation.
The 15 s configured stop time is a finite-time guard if the target is not reached;
it does not mean the nominal model takes 15 s to accelerate.

## Active parameter mapping

The model stores RE in its own model workspace, initially copied from
royal_enfield_parameters(). Changing that function alone will not update the
stored snapshot. Sources and applicability caveats remain in the
[Step 1 specification](specs/plant-models/re650/re650-system-architecture.md).

Paths below are relative to RE650_Step03_Longitudinal and were resolved from
actual block IDs after building.

| Parameter | Current value | Units | Source / uncertainty | Consumer block |
|---|---:|---|---|---|
| RE.engineTorque_Nm | 45 | Nm | Assumed constant, unmeasured | Engine_torque_Nm |
| RE.primaryRatio | 2.051 | 1 | Manufacturer reference, rounded | Third_gear_drivetrain/Primary_reduction |
| RE.thirdGearRatio | 1.429 | 1 | Manufacturer reference, rounded | Third_gear_drivetrain/Third_gear_reduction |
| RE.finalDriveRatio | 2.533 | 1 | Manufacturer reference, rounded | Third_gear_drivetrain/Final_chain_reduction |
| RE.driveEfficiency | 0.90 | 1 | Assumption | Third_gear_drivetrain/Drivetrain_efficiency |
| RE.rollingRadius_m | 0.3196 | m | Nominal tyre geometry, not measured loaded radius | Third_gear_drivetrain/Wheel_torque_to_force |
| RE.totalMass_kg | 302 | kg | Provisional bike mass plus user load estimate | Force_to_acceleration |
| RE.initialSpeed_mps | 40/3.6 | m/s | User scenario | Speed_mps |
| RE.targetSpeed_mps | 80/3.6 | m/s | User scenario | Reach_80_kmh |
| RE.headwind_mps | 0 | m/s | Still-air assumption | Road_resistance/Headwind_mps |
| RE.airDensity_kgpm3 | 1.225 | kg/m^3 | Reference environment assumption | Road_resistance/Aerodynamic_drag_N |
| RE.dragArea_m2 | 0.60 | m^2 | Assumed bike-plus-rider CdA | Road_resistance/Aerodynamic_drag_N |
| RE.rollingCoefficient | 0.015 | 1 | Assumption | Road_resistance/Rolling_resistance_N |
| RE.gravity_mps2 | 9.81 | m/s^2 | Rounded conventional constant | Road_resistance/Rolling_resistance_N; Grade_resistance_N |
| RE.roadGrade_rad | 0 | rad | Flat-road scenario assumption | Road_resistance/Rolling_resistance_N; Grade_resistance_N |
| RE.totalRatio | Product of the three reductions | 1 | Derived, keep consistent with drivetrain | Speed_to_engine_rpm |
| KmhPerMps | 3.6 | (km/h)/(m/s) | Unit conversion | Convert_to_kmh |

The K&N filter has no separate gain. A measured effect has not been established.
Rotating inertia, torque variation with rpm, throttle rise time, shifts, slip,
and measurement dynamics remain outside this version.

## Nominal simulation actually run

These values are simulation results with the assumptions above, not road-test
measurements or a validated forecast of this bike.

| Quantity | At 40 km/h | At 80 km/h |
|---|---:|---:|
| Engine torque | 45 Nm | 45 Nm |
| Drive force | 940.77 N | 940.77 N |
| Air drag | 45.37 N | 181.48 N |
| Rolling resistance | 44.44 N | 44.44 N |
| Grade resistance | 0 N | 0 N |
| Total resistance | 89.81 N | 225.92 N |
| Acceleration | 2.818 m/s^2 | 2.367 m/s^2 |
| Predicted engine speed | 2464.6 rpm | 4929.3 rpm |

Simulated time from 40 to 80 km/h: 4.255794 s. The crossing condition stopped
the nominal run at 80 km/h. Solver: ode45, max step 0.01 s, relative tolerance
1e-6, absolute tolerance 1e-8. Reporting six decimals records the numerical run;
it does not imply physical accuracy to six decimals.

Connection checks passed at root and within both new subsystems. The model ran
successfully. MATLAB Code Analyzer reported no issues in run_step03_demo.m.
The Diagnostic Viewer query returned no messages, but no Viewer stage was
recorded; this is not an independent certification of no simulation warnings.
Full analytical and numerical robustness checks from Step 4 are still pending.

## How to rerun and inspect

Press Run in the model and open Speed_scope or Engine_rpm_scope. To print the
summary in MATLAB, enter:

```matlab
run_step03_demo
```

For direct access to logs, optionally request the function's outputs:

```matlab
[summary, out] = run_step03_demo();
```

Choose unused variable names if summary or out already contains work to retain.
out.logsout contains named speed, rpm, acceleration, torque and force signals.
The function reads simulation logs and prints results; it does not import OBD
data, tune parameters, alter firmware or export simulated data as a real log.
If the target is not reached by the finite stop time, elapsedToTarget_s is NaN.

Pause for the user's response before Step 4: verification and interpretation.
