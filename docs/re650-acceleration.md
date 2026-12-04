# Royal Enfield Interceptor 650 acceleration model

`RE650_Acceleration.slx` is a standalone simulation of full-throttle
acceleration from 40 to 80 km/h in fixed third gear, with clutch engaged
and no tyre slip. It combines RPM-dependent engine torque, drivetrain
ratios and efficiency, road resistance, and lumped rotating inertia.
This is an unvalidated engineering approximation; original recordings are now included for a preliminary comparison;
see [VALIDATION.md](VALIDATION.md) for the current evidence and limitations.

## Open and run

Open `RE650_Acceleration.slx` and click **Run**. No earlier model, MATLAB
project, initialization script or external parameter file is required.
The model stops at 80 km/h, with a 15-second simulation time limit.
Speed, engine RPM and torque are available in the Scope blocks.

The model workspace stores `RE`, `TorqueMap`, `Rotating` and `KmhPerMps`
inside the `.slx` file. In Model Explorer, select the model workspace
to inspect or edit these values, then save the model. The parameter
functions under `src/` document the original choices; editing them
does not automatically update the saved model workspace.

## Evidence and parameter choice

Verified moments of inertia for this Interceptor's wheels, engine and
transmission were not obtained. No component inertias were invented or
claimed as manufacturer data. Instead, use a single effective parameter:

```text
Rotating.equivalentMass_kg = 20
```

20 kg is a demonstration choice, not a measured or calibrated value and not
an assertion about the most likely real-bike inertia. The additional 0 kg and
40 kg examples illustrate sensitivity; they are not uncertainty bounds.

The equivalent-mass method is described in the Chalmers
[Vehicle Dynamics Compendium](https://research.chalmers.se/publication/513850/file/513850_AdditionalFile_6d6b2921.pdf),
Longitudinal Dynamics, equation 3.10 in the indexed edition. Its physical
basis is the kinetic energy of components constrained to rotate with vehicle
speed under fixed gearing and no slip. The web reader could not load the
complete large PDF; the indexed equation/excerpt was available.

For ideal fixed kinematics, with omega_i = c_i*v:

```text
E = 0.5*m*v^2 + sum(0.5*J_i*omega_i^2)
  = 0.5*(m + sum(J_i*c_i^2))*v^2
m_rot = sum(J_i*c_i^2)
```

The present parameter is a lumped acceleration-load equivalent at the vehicle
coordinate, used together with the existing drive-efficiency assumption.
No unique physical wheel/engine inertias can be inferred from it. Reflection
of individual shaft inertias through a lossy drivetrain would require a more
detailed convention and supporting data. This single fixed-third-gear value
must not be carried unchanged into other gears or clutch-slip manoeuvres.

## Implemented equations

```text
m_actual = 302 kg                    [provisional mass]
m_rot = 20 kg                       [demonstration assumption]
m_effective = m_actual + m_rot       [322 kg for acceleration]
F_net = F_drive - F_road
a = F_net / m_effective
F_rot_diagnostic = m_rot*a
```

The rotating parts are already included in the motorcycle's actual mass for
their translational motion. m_rot represents their additional rotational
energy, not another physical mass or payload. It does not increase weight,
rolling resistance or grade resistance. Those continue to use m_actual.

The diagnostic rotational load is not also subtracted from net force;
doing so would count its acceleration effect twice. With positive acceleration,
it indicates the part of the generalized net force accelerating the lumped
rotating inertia. The drivetrain's Drive_force_N signal remains a torque-derived
available force before this rotational acceleration load, rather than a direct
prediction of measured tyre contact-patch traction.

At fixed m_rot, stored rotational energy in this model is 0.5*m_rot*v^2.
It is an energy-storage term, not a frictional loss or brake force. A detailed
wheel/shaft model would be needed to resolve each component's contribution.

## Simulink implementation

Vehicle_and_rotating_inertia (block SID 48) computes acceleration. Inside it:

- Actual_vehicle_mass_kg (53) reads RE.totalMass_kg.
- Rotating_equivalent_mass_kg (54) reads Rotating.equivalentMass_kg.
- Effective_inertial_mass_kg (55) adds those values.
- Net_force_divided_by_mass (56) divides input net force by effective mass.
- Rotational_load_N (57) computes the diagnostic m_rot*a signal.
- Log_rotational_load (58) terminates that diagnostic branch; signal logging
  records its values without feeding them back into the dynamics.

The subsystem output connects to the speed Integrator. Third gear remains
fixed. The engine uses a provisional two-point torque curve. Road resistance
includes aerodynamic drag, rolling resistance and road grade. Clutch slip
and throttle buildup are omitted.

## Actual simulation results

| Assumed equivalent rotating mass | Effective inertial mass | Simulated 40-80 time |
|---:|---:|---:|
| 0 kg | 302 kg | 3.774067 s |
| 20 kg, nominal demonstration | 322 kg | 4.024005 s |
| 40 kg, exploratory example | 342 kg | 4.273943 s |

For the nominal case, acceleration falls from 2.812 to 2.669 m/s^2.
The rotational-load diagnostic falls from 56.24 to 53.37 N. Rolling resistance
remains 44.439 N. Added lumped rotational energy over 40-80 km/h is 3703.704 J.
These are simulated values under the assumptions, not road measurements.

## Checks actually completed

1. Structure check found no unconnected ports or dangling lines.
2. The zero-inertia case reached 80 km/h in 3.774067 s.
3. For this autonomous fixed-gear model, forces depend on speed, not elapsed
   time. Therefore elapsed time scales with effective mass:

   ```text
   t_with_inertia = t_zero * (m_actual + m_rot)/m_actual
   ```

   The nominal simulation differed from that prediction by about 8.9e-15 s.
   The runtime numerical check requires discrepancy below 1e-4 s; it is specific
   to this time-independent model and would need revision for future throttle lag.
4. A separate check integrated (F_drive-F_road)*v over the nominal run:
   59629.623481 J. Total model kinetic-energy gain was 59629.629630 J;
   relative discrepancy was about 1.03e-7, consistent with numerical integration.
   This checks the lumped model's energy accounting, not real-bike accuracy.
5. The nominal run stopped at 80 km/h and reported no errors or warnings in
   SimulationMetadata.ExecutionInfo.
6. Code Analyzer reported no issues in the three new MATLAB functions.
7. Temporary parameter overrides were restored; the model workspace retained
   the nominal 20 kg value afterward. The nominal case was run last for Scopes.

## Files and optional comparison

Models are under `models/`, parameter functions under `src/`, run/plot helpers under `scripts/`, and diagram images under `docs/images/`:

| File | Purpose |
|---|---|
| RE650_Acceleration.slx | Standalone acceleration model |
| royal_enfield_rotating_inertia.m | Assumption and exploratory-case settings |
| run_re650_acceleration.m | Run 0/nominal/40 kg cases and check time scaling |
| plot_re650_inertia_comparison.m | Plot simulated speed traces on one axes |
| RE650_Acceleration.png | Root diagram export |
| RE650_InertiaSubsystem.png | Inertia subsystem diagram export |
| RE650_InertiaComparison.png | Exploratory speed comparison |
| docs/re650-acceleration.md | Model explanation |

The optional comparison helpers use the saved model workspace and temporary
SimulationInput overrides. With the project open, run:

```matlab
[summary, out, cases] = run_re650_acceleration();
plot_re650_inertia_comparison(cases);
```

Use unused variable names if these already contain work. The demo checks that the project model resolves locally, simulates it if closed, and uses temporary SimulationInput overrides. The plot
function creates a figure and leaves it open; it does not export files itself.


## Standalone verification (2026-12-03)

The model was renamed and its description and diagram annotation generalized.
All simulation variables resolve to the embedded model workspace. No referenced
models, linked library blocks, external data dictionary or initialization
callbacks are required. The nominal speed trace and 40-80 km/h time were
checked against the saved pre-rename simulation.
