> Historical teaching/design stage. Paths now use `models/`, `src/` and `scripts/`. For current measurement evidence see [VALIDATION.md](VALIDATION.md).

# Step 2: force to acceleration to speed

Completed 2026-11-29. This is an intermediate teaching model, not a validated
Interceptor model. At this teaching stage the real 40–80 km/h manoeuvre had not yet been recorded. The current model includes a preliminary recording comparison.

Open `RE650_Step02_ForceToSpeed.slx` from `models/examples/`. The diagram is also
exported as `RE650_Step02_ForceToSpeed.png`. The model and its speed Scope were
opened in the running MATLAB session.

## Follow the diagram from left to right

| Block | Meaning in this example |
|---|---|
| Drive_force_N | Constant forward force of 302 N, chosen for easy arithmetic |
| Resistance_N | Constant 0 N for this first step |
| Net_force_N | Subtract resistance from drive force |
| Force_to_acceleration | Multiply net force by 1 / total mass: 302 / 302 = 1 m/s^2 |
| Speed_mps | Integrate acceleration over time; initial speed is 40/3.6 m/s |
| Convert_to_kmh | Multiply speed in m/s by 3.6 |
| Speed_scope | Show speed against simulation time |
| Speed_kmh | Model output available for later comparison |

The Integrator's `1/s` icon means integration in this continuous-time block.
Its output starts at the initial speed, then accumulates changes in speed.
At 1 m/s^2, each second adds 1 m/s, equivalent to 3.6 km/h.
The Gain blocks use symbolic parameters; their generic K icons are gains,
not negative force signs. Double-click to inspect the gain expressions.

## Parameters and rerunning

The model stores a snapshot named `RE` in its **model workspace**. It was
created using `royal_enfield_parameters()`. This keeps the saved model
self-contained. Editing the parameter function does not automatically update
the saved snapshot; later changes should deliberately reload it.

The additional model-workspace variables are `TeachingDriveForce_N = 302`,
`TeachingResistance_N = 0`, and `KmhPerMps = 3.6`. Engine torque, drivetrain
ratios, drag and rolling coefficients in RE are not active in this step.

Press Run in the model, then double-click Speed_scope to inspect the trace.
Alternatively, run `run_step02_demo` from MATLAB with this project open.
That function runs the fixed teaching case and compares it with its analytical
reference. Its reference is specific to the current teaching parameters;
changing those parameters requires changing or retiring that reference.

## Actual verification result

- Structure check: no unconnected ports or dangling lines.
- Simulated interval: 0 to 5 s, using variable-step ode45, max step 0.01 s.
- Initial speed: 40 km/h. Final speed: 58 km/h.
- Reference: speed_kmh(t) = 40 + 3.6*t.
- Maximum speed error over logged samples: approximately 1.63e-13 km/h.
- Maximum acceleration error from 1 m/s^2: 0 m/s^2.
- MATLAB Code Analyzer: no issues in `run_step02_demo.m`.

Signal logging was explicitly enabled and verified on acceleration, speed
in m/s and speed in km/h. The reference comparison checks the numerical
implementation of this teaching case; it does not demonstrate real-bike accuracy.

## Next checkpoint

Wait for the user's response. Step 3 replaces the teaching force with a
torque-to-force drivetrain and adds air/rolling/grade resistance. It will also
expose predicted engine rpm. Keep the Step 2 file as a learning checkpoint;
create a separate model file for the next major version.
