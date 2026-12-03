# Parameters, equations and scope

## Main assumptions

| Quantity | Default | Evidence or limitation |
|---|---:|---|
| Initial / target speed | 40 / 80 km/h | Fixed third-gear manoeuvre |
| Bike / rider and equipment | 217 / 85 kg | 302 kg actual mass; approximate, not a weighed test configuration |
| Equivalent rotating mass | 20 kg | Demonstration assumption; 0 and 40 kg are exploratory examples, not confidence bounds |
| Primary × third × final ratio | 2.051 × 1.429 × 2.533 | Fixed overall ratio 7.423916507 |
| Rolling radius | 0.3196 m | Nominal tyre geometry, not measured loaded radius |
| Drivetrain efficiency | 0.90 | Constant assumption |
| Torque lookup | 47.6091 Nm at 2500 rpm; 52.3 Nm at 5150 rpm | Provisional donor trend normalized to an engine-rating reference; not this motorcycle's measured torque map |
| Torque interpolation | Linear; endpoint hold | No validated extrapolation |
| Air density | 1.225 kg/m³ | Baseline not corrected to the reported 5°C conditions |
| Drag area | 0.60 m² | Assumption; rider posture and wind unmeasured |
| Rolling coefficient | 0.015 | Assumption; damp/uneven surface not represented explicitly |
| Grade / headwind | 0 / 0 | Reported approximately level; neither measured |

The torque reference and donor attribution are preserved in [royal_enfield_torque_curve.m](../src/royal_enfield_torque_curve.m). A normalized rear-wheel dyno trend does not establish the true crankshaft torque curve of the recorded bike. The source functions document the default values; the `.slx` model contains the active workspace snapshots.

## Force balance

```text
engine RPM = speed / rolling radius × total ratio × 60/(2π)
drive force = engine torque × total ratio × efficiency / rolling radius
road force = aerodynamic drag + rolling resistance + grade resistance
acceleration = (drive force − road force) / (actual mass + equivalent rotating mass)
```

Actual mass is used for weight, rolling resistance and grade. Equivalent rotating mass accounts for extra kinetic energy under fixed gearing; it is not also subtracted as a resistance force. The logged `Rotational_load_N` is diagnostic. Changing gear would change the reflected inertia, so this single value must not be used indiscriminately for other gears.

Full throttle is assumed throughout the simulation. Recorded `throttle_pct` and `load_pct` screen operating conditions; they are not model inputs. `load_pct` is an ECU-reported normalized quantity, not vehicle weight or a calibrated torque measurement. Do not equate 95.3% reported throttle directly with a 0.953 multiplier on torque.

## Temporary parameter experiments

Editing a function in `src/` does **not** update the embedded model workspace. To change one simulation without saving or tuning the supplied model:

```matlab
open_re650_project
[summary, out, cases] = run_re650_acceleration;
RE = getVariable(get_param('RE650_Acceleration','ModelWorkspace'),'RE');
RE.airDensity_kgpm3 = 1.27;  % example only; depends on pressure and temperature
in = Simulink.SimulationInput('RE650_Acceleration');
in = in.setVariable('RE', RE, 'Workspace', 'RE650_Acceleration');
out = sim(in);
```

The field names and units are documented in `src/royal_enfield_parameters.m`. To persist a deliberately selected new baseline, use Model Explorer's model workspace, save a separately named copy, and record its assumptions. The normal project runners do not calibrate or save a modified model.

For the nominal model, 40–80 takes approximately 4.024005 s. Equivalent rotating masses 0, 20 and 40 kg give 3.774067, 4.024005 and 4.273943 s. These illustrate sensitivity to one assumption while all others are fixed; they do not prove which value is correct.
