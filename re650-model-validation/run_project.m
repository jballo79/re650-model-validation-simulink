function results = run_project()
%RUN_PROJECT Run the full standalone simulation and measurement comparison.
%   RESULTS = RUN_PROJECT opens this project, runs exploratory inertia cases,
%   compares the nominal model with bundled recordings, and saves figures.
%   No model parameters are calibrated or saved and no input CSV is changed.
open_re650_project();
[summary, out, cases] = run_re650_acceleration();
inertiaFigure = plot_re650_inertia_comparison(cases);
validation = run_re650_validation();
folder = char(validation.OutputFolder);
exportgraphics(inertiaFigure, fullfile(folder, 'inertia_comparison.png'), 'Resolution', 150);
savefig(inertiaFigure, fullfile(folder, 'inertia_comparison.fig'));
save(fullfile(folder, 'inertia_results.mat'), 'summary', 'cases');
diagnostics = plot_re650_diagnostics(fullfile(folder, 'validation_results.mat'));
results.OutputFolder = validation.OutputFolder;
results.SimulationSummary = summary;
results.Simulation = out;
results.Validation = validation;
results.Diagnostics = diagnostics;
results.InertiaFigure = inertiaFigure;
fprintf('\nPreliminary comparison complete. No calibration or model-validation pass is claimed.\n');
fprintf('Results: %s\n', folder);
end
