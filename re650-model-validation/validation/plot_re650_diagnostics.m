function diagnostics = plot_re650_diagnostics(resultFile)
%PLOT_RE650_DIAGNOSTICS Plot 40-75 diagnostics from a frozen validation result.
%   No simulation, parameter changes, source CSV edits or SDI imports occur.
%   RESULTFILE is the validation_results.mat produced by run_re650_validation.

if nargin == 0
    root = fileparts(fileparts(mfilename('fullpath')));
    candidates = dir(fullfile(root, 'results', '*', 'validation_results.mat'));
    assert(~isempty(candidates), 'Run run_re650_validation or run_project first.');
    [~, latest] = max([candidates.datenum]);
    resultFile = fullfile(candidates(latest).folder, candidates(latest).name);
end
loaded = load(resultFile, 'results');
r = loaded.results;
stamp = char(datetime('now', 'TimeZone', 'Europe/Berlin', ...
    'Format', 'yyyyMMdd_HHmmss_SSS'));
folder = fullfile(fileparts(resultFile), ['diagnostics_' stamp]);
assert(~isfolder(folder), 'Refusing to overwrite an existing diagnostic set.');
mkdir(folder);
levels = 40:5:75;
edges = [40 50 60 70 75];
simTimes = interp1(r.SimulationSpeed.Data(:), ...
    r.SimulationSpeed.Time(:), levels, 'linear');
n = numel(r.Recordings);
times = zeros(n, numel(levels));
lower = times;
upper = times;
segmentTimes = zeros(n, numel(edges)-1);
segmentLower = segmentTimes;
segmentUpper = segmentTimes;
labels = strings(1, n);
rows = cell(1, n);
for k = 1:n
    rec = r.Recordings{k};
    labels(k) = string(rec.Name);
    if rec.Target < 80 || ~rec.Metrics.SteadyHighThrottle40to75
        labels(k) = labels(k) + " (secondary)";
    end
    brackets = zeros(numel(levels), 2);
    for j = 1:numel(levels)
        [t, brackets(j, :)] = crossing(rec.Data.speed_kph, levels(j), rec.T40 - 1e-8);
        times(k, j) = t - rec.T40;
        lower(k, j) = max(0, brackets(j, 1) - brackets(1, 2));
        upper(k, j) = brackets(j, 2) - brackets(1, 1);
    end
    % The reference crossing is exactly zero by the alignment definition.
    lower(k, 1) = 0;
    upper(k, 1) = 0;
    assert(abs(times(k, end) - rec.Metrics.Measured40to75_s) < 1e-8);
    [~, edgeIndices] = ismember(edges, levels);
    segmentTimes(k, :) = diff(times(k, edgeIndices));
    segmentLower(k, :) = max(0, ...
        brackets(edgeIndices(2:end), 1) - brackets(edgeIndices(1:end-1), 2))';
    segmentUpper(k, :) = ...
        (brackets(edgeIndices(2:end), 2) - brackets(edgeIndices(1:end-1), 1))';
    assert(abs(sum(segmentTimes(k, :)) - times(k, end)) < 1e-8);
    assert(all(lower(k, :) <= times(k, :) + 1e-8));
    assert(all(upper(k, :) >= times(k, :) - 1e-8));
    rows{k} = table(repmat(string(rec.Name), numel(levels), 1), levels', ...
        times(k, :)', lower(k, :)', upper(k, :)', simTimes', ...
        (simTimes - times(k, :))', 'VariableNames', ...
        {'Recording','Threshold_kph','MeasuredTime_s','SamplingLower_s', ...
        'SamplingUpper_s','SimulationTime_s','SimulationDelay_s'});
end
thresholds = vertcat(rows{:});

% 1: Accumulated time mismatch locates where the simulated pull falls behind.
[f1, ax] = newFigure('Time deficit through the acceleration');
for k = 1:n
    delay = simTimes - times(k, :);
    p = errorbar(ax, levels(2:end), delay(2:end), ...
        upper(k, 2:end)-times(k, 2:end), ...
        times(k, 2:end)-lower(k, 2:end), '.-', ...
        'LineWidth', 1.4, 'MarkerSize', 15, 'CapSize', 5);
    p.SeriesIndex = k+1;
    if contains(labels(k), 'secondary'), p.LineStyle = '--'; end
end
yline(ax, 0, ':', 'Same elapsed time', 'HandleVisibility', 'off');
xlabel(ax, 'Speed threshold reached (km/h)');
ylabel(ax, 'Simulation time minus measured time (s)');
title(ax, 'Where does the simulation lose time?');
subtitle(ax, 'Positive = simulation slower; whiskers show sampling brackets only');
ax.XTick = levels;
xlim(ax, [43 77]);
legend(ax, labels, 'Location', 'northwest');
saveChart(f1, folder, '01_time_deficit');

% 2: Broad speed bands avoid an unstable point-by-point speed derivative.
[f2, ax] = newFigure('Time spent in each speed band');
simSegments = diff(interp1(r.SimulationSpeed.Data(:), ...
    r.SimulationSpeed.Time(:), edges, 'linear'));
bars = bar(ax, 1:numel(edges)-1, [simSegments; segmentTimes]', 'grouped');
bars(1).SeriesIndex = 1;
for k = 1:n, bars(k+1).SeriesIndex = k+1; end
drawnow;
for k = 1:n
    e = errorbar(ax, bars(k+1).XEndPoints, segmentTimes(k, :), ...
        segmentTimes(k, :)-segmentLower(k, :), ...
        segmentUpper(k, :)-segmentTimes(k, :), ...
        'LineStyle', 'none', 'CapSize', 4, 'HandleVisibility', 'off');
    e.SeriesIndex = k+1;
end
ax.XTick = 1:numel(edges)-1;
ax.XTickLabel = compose('%d-%d', [edges(1:end-1)' edges(2:end)']);
xlabel(ax, 'Speed band (km/h)');
ylabel(ax, 'Time spent in band (s)');
title(ax, 'Which part of the pull differs?');
subtitle(ax, 'Lower = faster; final band is only 5 km/h; whiskers are sampling bounds');
ylim(ax, [0 1.15*max([simSegments segmentUpper(:)'])]);
legend(ax, bars, ["Simulation", labels], 'Location', 'northeast');
saveChart(f2, folder, '02_speed_band_times');

% 3: Evaluate model residuals at acquired speed times, without resampling data.
[f3, ax] = newFigure('Speed prediction error at original sample times');
for k = 1:n
    residual = r.Recordings{k}.SpeedResidual;
    p = plot(ax, residual(:, 1), residual(:, 2), '.-', ...
        'LineWidth', 1.4, 'MarkerSize', 13);
    p.SeriesIndex = k+1;
    if contains(labels(k), 'secondary'), p.LineStyle = '--'; end
end
yline(ax, 0, ':', 'Exact speed match', 'HandleVisibility', 'off');
xlabel(ax, 'Time since upward 40 km/h crossing (s)');
ylabel(ax, 'Simulation speed minus recorded speed (km/h)');
title(ax, 'Speed error during 40-75 km/h');
subtitle(ax, 'Negative = model predicts too little speed; dots are original speed samples');
legend(ax, labels, 'Location', 'southwest');
ax.YTick = floor(ax.YLim(1)):1:ceil(ax.YLim(2));
saveChart(f3, folder, '03_speed_error');

% 4: Show timing precision and repeatability rather than hiding them in a mean.
[f4, ax] = newFigure('40-75 timing and source sampling bounds');
for k = 1:n
    p = errorbar(ax, k, times(k, end), times(k, end)-lower(k, end), ...
        upper(k, end)-times(k, end), 'o', 'LineWidth', 2, ...
        'MarkerSize', 9, 'CapSize', 12, 'HandleVisibility', 'off');
    p.SeriesIndex = k+1;
    text(ax, k+.06, times(k, end), sprintf('%.3f s', times(k, end)), ...
        'VerticalAlignment', 'middle');
end
yline(ax, simTimes(end), '--', sprintf('Simulation %.3f s', simTimes(end)), ...
    'LineWidth', 1.6);
ax.XTick = 1:n;
ax.XTickLabel = labels;
xlim(ax, [.55 n+.6]);
ylim(ax, [min(lower(:, end))-.05 max([upper(:, end); simTimes(end)])+.08]);
ylabel(ax, 'Elapsed time from 40 to 75 km/h (s)');
title(ax, 'How repeatable and well resolved are the recordings?');
subtitle(ax, 'Dots: linear crossing estimates; whiskers: sampling bounds, not confidence intervals');
saveChart(f4, folder, '04_40to75_timing_bounds');

diagnostics.OutputFolder = string(folder);
diagnostics.Thresholds = thresholds;
diagnostics.SegmentTimes_s = [simSegments; segmentTimes];
diagnostics.SegmentEdges_kph = edges;
diagnostics.SourceResult = string(resultFile);
diagnostics.Figures = [f1 f2 f3 f4];
diagnostics.TestConditions = struct('AmbientTemperature_C', 5, ...
    'Surface', 'Damp and uneven (rider report)', ...
    'Slope', 'Approximately zero (estimated, not measured)', ...
    'TotalMass', 'Not measured; baseline still assumes 302 kg');
writetable(thresholds, fullfile(folder, 'threshold_metrics.csv'));
savedData = rmfield(diagnostics, 'Figures');
save(fullfile(folder, 'diagnostic_data.mat'), 'savedData');
notes = ["# 40-75 diagnostic plots"; ""; ...
    "Uses the frozen validation result; no simulation, tuning, SDI import or source edit."; ...
    "O0017 and O0020 are primary attempts. O0009 is secondary with variable throttle."; ...
    "Only a constant 40 km/h time offset is applied; endpoints are never time-stretched."; ...
    "Crossings use adjacent original speed samples and linear interpolation."; ...
    "Whiskers are conservative source-sampling brackets, not statistical confidence intervals."; ...
    "They omit speed bias, ECU latency, wind, grade and mass uncertainty. Shared crossing errors are correlated."; ...
    "Speed-band times use broad bands, avoiding noisy differentiation of integer-km/h speed samples."; ...
    "The final 70-75 band is narrower and should not be compared as equal delta-speed to the other bars."; ...
    "User reports 5 C, damp/uneven road, approximately level, unmeasured total mass."; ...
    "The frozen baseline remains unchanged: 1.225 kg/m3 air density, 302 kg actual mass, 20 kg equivalent rotating mass."; ...
    "Two primary attempts cannot establish population repeatability or a confidence interval."; ...
    "No acceptance tolerance has been chosen; no validation pass is claimed."];
writelines(notes, fullfile(folder, 'README.md'));
disp(thresholds(thresholds.Threshold_kph == 75, :));
disp(array2table(diagnostics.SegmentTimes_s, 'RowNames', cellstr(["Simulation", labels])));
fprintf('Diagnostic plots: %s\n', folder);
figure(f1);
end

function [t, bracket] = crossing(points, level, earliest)
i = find(points(1:end-1, 2) < level & points(2:end, 2) >= level);
candidate = points(i, 1) + (level-points(i, 2)) .* ...
    (points(i+1, 1)-points(i, 1)) ./ (points(i+1, 2)-points(i, 2));
j = find(candidate >= earliest, 1);
assert(~isempty(j), 'Required upward crossing is missing.');
t = candidate(j);
bracket = points([i(j), i(j)+1], 1)';
end

function [fig, ax] = newFigure(name)
fig = figure('Name', ['RE650 — ' name], 'NumberTitle', 'off', ...
    'Position', [100 100 1180 720]);
ax = axes(fig);
hold(ax, 'on');
grid(ax, 'on');
ax.FontSize = 12;
ax.GridAlpha = .15;
end

function saveChart(fig, folder, name)
exportgraphics(fig, fullfile(folder, [name '.png']), 'Resolution', 150);
savefig(fig, fullfile(folder, [name '.fig']));
end
