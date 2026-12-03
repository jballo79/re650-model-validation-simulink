> Historical teaching/design stage. Paths now use `models/`, `src/` and `scripts/`. For current measurement evidence see [VALIDATION.md](../../../VALIDATION.md).

# Royal Enfield 650: system and architecture

Status: draft for the first learning checkpoint. Updated 2026-11-29.

## Purpose and evidence

Build an understandable Simulink model of a 2021 Interceptor accelerating
from 40 to 80 km/h in third gear. Later compare predicted speed with an ESP32
OBD recording, for learning Simulink and vehicle-model validation.
At this historical design stage no target-manoeuvre recording existed. Current recordings support a preliminary comparison, with no accuracy-validation pass claimed.

The user reports a standard motorcycle with a K&N air filter, about 85 kg
additional load, an approximately flat road, and the clutch fully engaged
throughout the acceleration. Treat these as intended conditions until recorded.

The first version has one continuous state: forward speed. It uses elementary
Simulink blocks, with no vehicle-specific blockset required and no controller.
It begins at the start of full-throttle acceleration; the preceding 40 km/h
steady-speed segment is for recording alignment, not part of the first model.

## Reference research and applicability

These are manufacturer references, not measurements of the user's motorcycle.

| Reference information | Value | Evidence and qualification |
|---|---|---|
| Engine capacity | 647.95 cc | [S1]; background information |
| Peak engine torque | 52.3 Nm at 5150 rpm | [S1, S2]; a single rated point, not a torque map |
| Rated power | 34.9 kW | [S1, S2]; S1 says 7250 rpm, S2 says 7150 rpm |
| Primary reduction | 2.051 | [S1]; stock reference |
| Third-gear reduction | 1.429 | [S1]; stock reference |
| Final reduction | 2.533 | [S1]; stock reference |
| Rear tyre size | 130/70-18 | [S1, S2]; confirm the tyre currently fitted |
| Fuel capacity | 13.7 L | [S1]; record actual fuel level for the test |
| Bike kerb mass | 217 kg, provisional | [S1] includes later LED/USB equipment; exact 2021 applicability unconfirmed |

Mass needs special care: an older official Euro 4 manual lists 213 kg
with 90% fuel and oil [S3]. Do not substitute a no-fuel specification for
kerb mass or add a full fuel mass to a figure that already includes fuel.
The current draft uses 217 + 85 = 302 kg. Weighing the test configuration or
checking the motorcycle's own manual would improve this before comparison.
Euro 4 versus Euro 5 remains to be confirmed for the actual motorcycle.

The searches did not establish a complete, exact-model-year engine torque map,
model-specific drag area, rolling coefficient, combined drive efficiency, or
rotating inertias. S5 lists a compatible K&N filter but gives no quantified
gain for this specific configuration. Record the modification; do not invent
a power increase. Older manufacturer torque descriptions are not a measured
Euro 5 curve and will not be used to create artificial curve points.

## First-model parameters

The executable parameter container is `royal_enfield_parameters.m` at project
root. Sourced gearing/tyre values above feed its calculations. All additional
numeric values below have an explicit origin.

| Parameter | Value | Unit | Origin / uncertainty | Planned consumer |
|---|---|---|---|---|
| Initial speed | 40 | km/h | User scenario; replace with measured initial speed later | Speed integrator |
| Target speed | 80 | km/h | User scenario | End condition / comparison |
| Additional mass | 85 | kg | User estimate; not weighed | Total mass |
| Total mass | 302 | kg | Provisional sum; fuel/variant/load uncertain | Inverse mass gain |
| Total third-gear ratio | Product of three ratios | 1 | Derived from S1; manufacturer ratios rounded | Drive gain / rpm |
| Nominal rear radius | 0.3196 | m | 18*0.0254/2 + 130*0.70/1000; geometric, not measured rolling radius | Drive gain / rpm |
| Engine-side torque | 45 | Nm | Deliberately chosen constant placeholder; not a full-throttle measurement | Torque constant |
| Combined drive efficiency | 0.90 | 1 | Chosen teaching assumption; unknown on this bike | Drive gain |
| Drag area, CdA | 0.60 | m^2 | Chosen teaching assumption; rider posture matters | Drag gain |
| Rolling coefficient | 0.015 | 1 | Chosen teaching assumption; tyre/surface dependent | Rolling force |
| Air density | 1.225 | kg/m^3 | Assumed reference environment; not measured test atmosphere | Drag gain |
| Gravity | 9.81 | m/s^2 | Rounded conventional constant | Rolling / grade force |
| Grade | 0 | rad | User's planned flat road; exact slope unknown | Grade force |
| Headwind | 0 | m/s | Initial still-air assumption; actual wind unknown | Relative airspeed |

Block paths will be recorded after the model exists. There are no blocks yet.

## Signal contract and components

All simulation signals are scalar doubles and continuous unless noted.
Forward speed/force is positive; uphill grade and headwind are positive.

| Classification | Signal | Unit | Role |
|---|---|---|---|
| u: prescribed excitation | Engine torque | Nm | Constant placeholder in v1; later full-load function of predicted rpm |
| w: environment | Headwind, grade | m/s, rad | Initially constants |
| y: comparison output | Predicted speed | km/h | Compared with OBD speed after a recording exists |
| z: diagnostic outputs | Acceleration, engine rpm, drive/drag/rolling force | m/s^2, rpm, N | Explain behaviour and check consistency |
| External reference only | Measured OBD speed, rpm, throttle position | km/h, rpm, % | Retain each signal's timestamps; not a speed command to the plant |

1. Engine excitation provides approximate engine-side torque.
2. Locked drivetrain converts torque to rear contact force using reduction,
   efficiency and effective rolling radius.
3. Road load computes aerodynamic, rolling and grade resistance.
4. Vehicle dynamics computes net force divided by mass and integrates it.
5. Unit conversion and rpm calculation expose comparison/diagnostic outputs.

```text
Engine torque -> Drivetrain -> Net force -> Acceleration -> Integrate -> Speed
                                 ^                                    |
                                 |----- Road resistance <-------------|
                                                                      |
                                 Engine rpm <-------------------------|
```

## Equations and limits

Use SI internally; convert speed to km/h only for presentation/comparison.
The force-balance approach follows the longitudinal mechanics in S4, implemented
with transparent basic blocks rather than using that specialized vehicle block.

```text
i_total = i_primary * i_third * i_final
F_drive = T_engine * i_total * eta / r_roll
v_air = v + headwind
F_air = 0.5 * rho * CdA * v_air * abs(v_air)
F_roll = Crr * m * g * cos(grade)          [forward motion only]
F_grade = m * g * sin(grade)
a = (F_drive - F_air - F_roll - F_grade) / m
dv/dt = a, with v(0) = 40/3.6 m/s
speed_kmh = 3.6 * v
rpm = v / r_roll * i_total * 60/(2*pi)
```

The intended operating interval is 40 to 80 km/h. The rolling formula is not
a standstill/reversing tyre model. v1 assumes no clutch or tyre slip, no gear
change, constant engine torque, constant drivetrain efficiency and no rotating
inertia. Rotating inertia would increase the effective acceleration load.
The constant torque represents an illustrative full-load approximation, not a
general throttle model. OBD throttle position and engine load are not torque.

There is no algebraic loop: speed feedback passes through a continuous
integrator. The only nonlinearity is aerodynamic resistance. A variable-step
ode45 solver is sufficient for this initial smooth, non-stiff model.

## Timing, comparison and future decisions

The simulation state is continuous. Real OBD signals are polled separately;
their rates, response delays, quantization and gaps must be measured from the
actual log. Do not impose an assumed 5 Hz rate or align different signals by row.
Use timestamps relative to the start of acceleration and preserve raw data.

Later refinements, after separate explanation and review: rpm-dependent
full-load torque, measured rolling radius, rotational inertia, throttle rise
time and recorded environmental conditions. No automatic complexity increase.

## Sources accessed 2026-11-29

- **S1:** [Royal Enfield UK technical specifications](https://www.royalenfield.com/content/dam/open-pdf/royal-enfield-interceptor_650-techincal-specifications-uk-english.pdf).
  Official manufacturer sheet, later equipment revision. Gearing, tyres,
  provisional kerb mass and engine reference ratings; not confirmed as 2021-specific.
- **S2:** [Royal Enfield Euro 5 owner manual](https://www.royalenfield.com/content/dam/open-pdf/royal-enfield-interceptor-650-owners-manual-uk-english-euro-5.pdf).
  Official indexed technical-specification excerpts, printed pp. 14 and 16.
  Full PDF could not be fetched by the web reader because of its size;
  publication/model-year applicability remains unconfirmed.
- **S3:** [Royal Enfield Euro 4 UK owner manual](https://www.royalenfield.com/content/dam/open-pdf/royal-enfield-interceptor-650-owners-manual-euro-4-uk.pdf).
  Official indexed weights section, printed p. 25; alternative 213 kg reference.
- **S4:** [MathWorks longitudinal vehicle equations](https://www.mathworks.com/help/vdynblks/ref/vehiclebody1doflongitudinal.html).
  Governing force-balance reference; its default vehicle parameters are not used.
- **S5:** [K&N Interceptor 650 filter listing](https://www.knfilters.com/air-filters/royal-enfield/interceptor-650).
  Manufacturer fitment listing, no measured gain assigned to the user's bike.

Next checkpoint: review this proposal before building the first Simulink blocks.
