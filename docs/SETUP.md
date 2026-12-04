# Setup and troubleshooting

## Required software

The supplied models and project were checked with MATLAB and Simulink R2026b. MATLAB alone cannot simulate an SLX file. The TOML project format and opener target R2026b; older releases are not supported by this package. Newer releases need rechecking. A desktop MATLAB session is the easiest way to view the diagrams and figures.

Only base MATLAB and Simulink are needed. The tests use MATLAB's function-based unit tests, not Simulink Test. No hardware, serial port, external data dictionary, custom library, compiled MEX file, or internet connection is needed for the bundled analysis.

## Open and run

Extract the complete folder to a writable location. In MATLAB select that folder as Current Folder, then run `open_re650_project`. The project adds `models`, `models/examples`, `src`, `scripts`, and `validation` to its path and registers `tests` as a test folder. Run `results = run_project;` for the full comparison, or open the main model and click Run for a single nominal simulation.

For software checks, run `checks = check_project;`. Tests also perform simulations and create a dated validation result folder. First runs can take longer while Simulink creates caches.

Each full comparison creates a new dated folder under `results/`. Diagnostic plots have a further dated subfolder. No previous result is overwritten. `derived/` contains disposable simulation caches. Both are excluded from Git; `examples/results/` is the curated, tracked example set.

## Common obstacles

| Symptom | Action |
|---|---|
| Another project is open | Use a separate MATLAB session, or resolve unsaved work and close that project yourself. The opener deliberately refuses to replace it. |
| A same-name model resolves outside this folder | Close that other model after resolving changes, select this root folder, and open this project. A fresh MATLAB session is simplest. The runner reports a path conflict rather than silently using the other model. |
| Model has unsaved changes | Save your intended baseline or discard your own changes deliberately, then rerun. Validation refuses a dirty model. |
| Edited parameter `.m` file has no effect | The model uses its embedded workspace. Follow [PARAMETERS.md](PARAMETERS.md) for a temporary simulation override. |
| Recording not found | Keep `data/recordings/` intact. The default analysis does not search the Desktop or an external drive. |
| CSV opens as one Excel column | It uses a comma delimiter and decimal point. Import with those settings; do not resave through regional Excel defaults. MATLAB reads these originals explicitly. |
| No SDI measured traces appear | These scripts create MATLAB figures and result files, not measured SDI runs. Open the saved PNG/FIG files or view the figures left open after `run_project`. |
| Project health check reports `Project:Checks:SLPRJ` after simulation | The generated `derived/slcache/slprj` cache is disposable and excluded from Git. It is not a failed simulation test; close MATLAB before removing caches if you want to check a clean source tree. |
| Cannot create result/cache files | Move the complete project to a folder where you can write files. |
| Results differ after editing | Compare `baseline/parameter_snapshot.json` and the saved model hash. The documented numbers apply to the supplied baseline. |

To run only the diagnostic plots from the latest local validation, call `plot_re650_diagnostics`. To choose an older result explicitly, pass its `validation_results.mat` path. These plots do not rerun or tune the model.
