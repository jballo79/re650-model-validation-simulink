# RE650 acceleration model and measurement comparison

A MATLAB/Simulink project that predicts a Royal Enfield Interceptor 650's full-throttle acceleration in third gear and compares it with recorded OBD speed and engine RPM.

The project contains a runnable physical model, three original vehicle recordings, reproducible comparison plots, and software checks. It is an independent learning project, with no manufacturer affiliation. **The model is provisional and has not passed an accuracy validation.**

![Current Simulink model](docs/images/RE650_Acceleration.png)

## Start here

Requires **MATLAB and Simulink R2026b**. Other releases have not been tested; the project opener enforces R2026b or newer. No Simulink Test, Statistics toolbox, Python, vehicle connection, or logger hardware is required to run the bundled comparison.

1. Download or clone this complete folder, including `data/recordings/`.
2. Start a fresh MATLAB session. Select this folder as the **Current Folder**.
3. Run these commands in the Command Window:

```matlab
open_re650_project
results = run_project;
```

This opens the project, runs the model and three illustrative inertia cases, compares the nominal model with the bundled recordings, and creates seven figures. PNG, editable FIG, MAT, CSV, a parameter snapshot, and a report are saved under a new `results/<timestamp>/` folder. Figures remain open. No measurements are imported into SDI by these scripts; Simulink can automatically add its own simulation runs to SDI.

To inspect the blocks, open `models/RE650_Acceleration.slx` from MATLAB's Files panel. It also runs directly with the Simulink **Run** button because its parameter values are stored inside the model. For the complete comparison, use `run_project`.

See [setup and troubleshooting](docs/SETUP.md) if another MATLAB project or a model of the same name is already open.

## What the model does

```text
speed → engine RPM → full-throttle torque lookup → drivetrain force
   ↑                                                   ↓
integrate acceleration ← net force / effective mass ← subtract road forces
```

The model uses a fixed third gear, a two-point RPM-dependent torque approximation, drivetrain efficiency, aerodynamic drag, rolling resistance, road grade, and lumped rotating inertia. It starts at 40 km/h and stops at 80 km/h. It does not model gear changes, clutch slip, tyre slip, throttle dynamics, or an ECU.

The default actual mass is 302 kg, with a further 20 kg of equivalent rotating mass used only in the acceleration denominator. The 20 kg value is an illustrative assumption, not measured additional payload. The [parameter guide](docs/PARAMETERS.md) explains every major assumption and how to make temporary changes safely.

## Example findings

| Run | Role | Recorded 40–75 | Recorded 40–80 |
|---|---|---:|---:|
| O0017 | Primary comparison | 3.100 s | 3.533 s |
| O0020 | Primary comparison | 3.267 s | 3.746 s |
| O0009 | Secondary, variable throttle | 3.115 s | Reaches 78 km/h: 3.215 s |
| Nominal simulation | Uncalibrated reference | 3.507 s | 4.024 s |

The nominal simulation accelerates more slowly than the two primary recordings. That identifies a mismatch; it does not establish whether torque, mass, speed calibration, wind, slope, or another assumption caused it. There are only two primary runs, with unmeasured mass and road conditions. The 40–80 endpoint also needs qualification because throttle release is near the end of the pulls. [Validation method and limits](docs/VALIDATION.md).

![Speed and measured data comparison](examples/results/speed_comparison.png)

Browse the [saved example plots and metrics](examples/results/README.md) without running MATLAB. Fresh results are generated from the bundled originals rather than these saved images.

## Contents

| Folder or file | Purpose |
|---|---|
| `models/RE650_Acceleration.slx` | Current complete model, with embedded parameters |
| `models/examples/` | Earlier constant-force, road-resistance, and torque-curve teaching stages |
| `src/` | Parameter documentation and file/model integrity helpers |
| `scripts/` | Simulation runners and illustrative plots |
| `validation/` | Read original recordings, align crossings, calculate metrics, plot diagnostics |
| `data/recordings/` | Three decoded/raw/metadata triplets and SHA-256 manifest |
| `tests/` | Seven MATLAB software checks; no invented vehicle acceptance threshold |
| `docs/` | Setup, assumptions, validation method, model explanation and design history |
| `examples/results/` | Small saved result set for browsing |
| `results/`, `derived/` | Generated local results and caches, excluded from Git |

Run the checks separately:

```matlab
checks = check_project;
```

See [verification evidence](docs/VERIFICATION.md) and [code/data provenance](docs/PROVENANCE.md). No license has been selected for redistribution; choose one and review the included measurements before publishing.
