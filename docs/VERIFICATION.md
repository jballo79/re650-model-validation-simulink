# Verification evidence

Checked on 2026-12-03 with MATLAB and Simulink R2026b on macOS, in a separate MATLAB batch process. The existing interactive project was not replaced. This establishes runnable software and numerical consistency, not a physical validation pass.

## Automated tests

`check_project` completed with **7 passed, 0 failed, 0 incomplete**. The checks cover:

1. Embedded parameters agree with their documentation functions and the model remains unmodified.
2. The constant-force teaching stage agrees with its analytical acceleration and speed solution.
3. Earlier road-resistance and torque-curve stages run, with the expected ordering of elapsed times.
4. Exploratory inertia cases obey the effective-mass time-scaling relation, net-force balance, monotonic speed and energy accounting.
5. The three original recordings reproduce their documented 40–75 timings and primary/secondary roles.
6. All nine bundled input files retain their recorded SHA-256 hashes.
7. Models and project functions resolve within this project, rather than a different same-name model on the MATLAB path.

`run_project` also completed end to end and exported all seven PNG/FIG plots, MAT results, CSV metrics, parameter/model snapshots and reports. Every one of the 17 MATLAB source/test files passed Code Analyzer with no reported issues after the opener's version check was updated.

## Numerical reference

| Check | Result |
|---|---:|
| Nominal 40–80 time | 4.024005 s |
| Nominal 40–75 time | 3.506797 s |
| 0 kg equivalent rotating mass, 40–80 | 3.774067 s |
| 40 kg equivalent rotating mass, 40–80 | 4.273943 s |
| Effective-mass scaling discrepancy | approximately 9e-15 s |
| Constant-force teaching speed error | approximately 1.6e-13 km/h |

Precision shown here is a software regression reference; the assumed physical inputs do not justify comparable real-world precision.

## Project checks and artifacts

All 12 MATLAB project health checks passed on the clean copy at its final folder location. Its main simulation and inertia cases also ran successfully there. The TOML configuration is valid and required folders resolve locally. Dependency analysis was refreshed and inspected (28 nodes, 69 edges in the clean copy). After simulations, MATLAB's general project health check flags the generated `derived/slcache/slprj` directory (`Project:Checks:SLPRJ`). This cache is excluded from Git and omitted from the delivered source copy. It does not indicate a failed physics test. The tests folder is registered as a test folder and is not placed on the project path, avoiding a package-path reordering warning.

The main and three teaching SLX files retain their source hashes. Original recordings are unchanged. No torque, mass, inertia or road-load parameter was fitted, no firmware was altered, and no new hardware test is claimed. Other MATLAB releases and operating systems have not been tested.
