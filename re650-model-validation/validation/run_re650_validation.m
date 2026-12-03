function results = run_re650_validation(recordingsFolder)
%RUN_RE650_VALIDATION Compare the unchanged RE650 plant with original logs.
%   RESULTS = RUN_RE650_VALIDATION uses the bundled original recordings.
%   Open this MATLAB project before calling this function.
%   No parameters are calibrated and no measured SDI runs are created.

projectRoot = fileparts(fileparts(mfilename('fullpath')));
if nargin == 0
    recordingsFolder = fullfile(projectRoot, 'data', 'recordings');
end
recordingsFolder = string(recordingsFolder);
model = 'RE650_Acceleration';
re650_assert_model_source(model);
if ~bdIsLoaded(model)
    in = Simulink.SimulationInput(model);
    out = sim(in);
    assert(any(strcmp(who(out), 'logsout')), 'Required signal logging is missing.');
end
assert(strcmp(get_param(model, 'Dirty'), 'off'), 'RE650Validation:UnsavedModel', ...
    'The model has unsaved changes. Save or resolve them before freezing a baseline.');

stamp = char(datetime('now', 'TimeZone', 'Europe/Berlin', ...
    'Format', 'yyyyMMdd_HHmmss_SSS'));
outputFolder = fullfile(projectRoot, 'results', stamp);
assert(~isfolder(outputFolder), 'Refusing to overwrite an existing result.');
mkdir(outputFolder);
mkdir(fullfile(outputFolder, 'baseline'));

% Freeze the saved diagram and its actual model-workspace snapshots.
baseline.Model = model;
baseline.ModelFile = get_param(model, 'FileName');
baseline.ModelSHA256 = fileSHA256(baseline.ModelFile);
baseline.Created = stamp;
baseline.Solver = get_param(model, 'Solver');
baseline.StopTime = get_param(model, 'StopTime');
workspace = get_param(model, 'ModelWorkspace');
variables = whos(workspace);
for k = 1:numel(variables)
    baseline.Parameters.(variables(k).name) = getVariable(workspace, variables(k).name);
end
[~, modelFileName, modelExtension] = fileparts(baseline.ModelFile);
copyfile(baseline.ModelFile, ...
    fullfile(outputFolder, 'baseline', [modelFileName modelExtension]));
assert(strcmp(fileSHA256(fullfile(outputFolder, 'baseline', ...
    [modelFileName modelExtension])), baseline.ModelSHA256));

sessionNumbers = [9 17 20];
targetSpeeds = [78 80 80];
recordings = cell(1, numel(sessionNumbers));
for k = 1:numel(sessionNumbers)
    path = fullfile(recordingsFolder, sprintf('O%04d.CSV', sessionNumbers(k)));
    recordings{k} = readOriginalRecording(path, targetSpeeds(k));
end

% A fresh reference run; all workspace overrides equal the frozen baseline.
% SimulationInput restores temporary settings. No model is saved or tuned.
existingRunIDs = Simulink.sdi.getAllRunIDs;
in = Simulink.SimulationInput(model);
for k = 1:numel(variables)
    in = in.setVariable(variables(k).name, ...
        baseline.Parameters.(variables(k).name), 'Workspace', model);
end
in = in.setModelParameter('SignalLogging', 'on', ...
    'SignalLoggingName', 'logsout', 'ReturnWorkspaceOutputs', 'on');
out = sim(in);
assert(any(strcmp(who(out), 'logsout')), 'Simulation did not return logsout.');
loggedNames = string(out.logsout.getElementNames);
assert(all(ismember(["Speed_kmh" "Engine_rpm"], loggedNames)), ...
    'Required speed/RPM signals are not logged.');
simSpeed = out.logsout.get('Speed_kmh').Values;
simRPM = out.logsout.get('Engine_rpm').Values;
assert(all(isfinite(simSpeed.Data(:))) && all(diff(simSpeed.Time) > 0));
assert(all(diff(simSpeed.Data(:)) > 0), 'Baseline speed must increase through the pull.');
assert(simSpeed.Data(end) >= 80 - 1e-5, 'Baseline did not reach 80 km/h.');

% Compare at acquired sample times, not at the denser interpolated export grid.
metricRows = cell(1, numel(recordings));
for k = 1:numel(recordings)
    [metricRows{k}, recordings{k}] = compareRecording( ...
        recordings{k}, simSpeed, simRPM);
end
metrics = struct2table([metricRows{:}]);

% Keep existing SDI data. sim may auto-add its own simulation run; no createRun.
afterRunIDs = Simulink.sdi.getAllRunIDs;
assert(all(ismember(existingRunIDs, afterRunIDs)), 'An existing SDI run is missing.');
baseline.NewSimulationSDIRunIDs = setdiff(afterRunIDs, existingRunIDs);
assert(strcmp(fileSHA256(baseline.ModelFile), baseline.ModelSHA256));
assert(strcmp(get_param(model, 'Dirty'), 'off'), 'The model was unexpectedly marked dirty.');
for k = 1:numel(variables)
    assert(isequaln(getVariable(workspace, variables(k).name), ...
        baseline.Parameters.(variables(k).name)), 'A model-workspace value changed.');
end
for k = 1:numel(recordings)
    assert(strcmp(fileSHA256(recordings{k}.Source), recordings{k}.SourceSHA256));
end

results.OutputFolder = string(outputFolder);
results.Metrics = metrics;
results.Baseline = baseline;
results.Recordings = recordings;
results.SimulationSpeed = simSpeed;
results.SimulationRPM = simRPM;
results.Status = 'Preliminary comparison; no calibration or validation pass claim';

% Saved analysis is independent of the displayed SDI session.
save(fullfile(outputFolder, 'validation_results.mat'), 'results', '-v7.3');
writetable(metrics, fullfile(outputFolder, 'validation_metrics.csv'));
writestruct(baseline, fullfile(outputFolder, 'baseline', 'parameter_snapshot.json'));
writeReport(results);
[speedFigure, rpmFigure] = makeFigures(results);
results.SpeedFigure = speedFigure;
results.RPMFigure = rpmFigure;
fprintf('\nRE650 VALIDATION SETUP — unchanged plant, no calibration\n');
disp(metrics(:, {'Recording', 'Role', 'Measured40to75_s', ...
    'Simulation40to75_s', 'Measured40toTarget_s', ...
    'Simulation40toTarget_s', 'SpeedRMSE40to75_kph'}));
fprintf('Results saved to: %s\n', outputFolder);
fprintf('Original CSVs/model unchanged. No measured SDI runs created.\n');
fprintf('O0009 is secondary/partial. 40–80 endpoints carry sampling/release uncertainty.\n');
end

function rec = readOriginalRecording(path, target)
assert(isfile(path), 'Recording not found: %s', path);
rec.Source = char(path);
[~, rec.Name] = fileparts(path);
rec.SourceSHA256 = fileSHA256(path);
rec.Target = target;
options = detectImportOptions(path, 'Delimiter', ',', 'Encoding', 'UTF-8');
options = setvartype(options, {'source', 'key', 'value_json', 'status'}, 'string');
options = setvartype(options, {'elapsed_ms', 'reply_elapsed_ms'}, 'double');
options = setvaropts(options, {'elapsed_ms', 'reply_elapsed_ms'}, 'DecimalSeparator', '.');
T = readtable(path, options);
required = ["elapsed_ms" "reply_elapsed_ms" "source" "key" "value_json" "status"];
assert(all(ismember(required, string(T.Properties.VariableNames))), ...
    'Use the original decoded O####.CSV, not a resampled plotting export.');
assert(all(T.source == "vehicle_obd"), 'This is not a vehicle recording.');
clock = T.reply_elapsed_ms;
missingClock = isnan(clock);
clock(missingClock) = T.elapsed_ms(missingClock);
clock = clock / 1000;
keys = ["speed_kph" "rpm" "throttle_pct" "load_pct"];
for key = keys
    mask = T.key == key & T.status == "ok";
    points = [clock(mask), str2double(T.value_json(mask))];
    assert(size(points, 1) >= 2 && all(isfinite(points), 'all'));
    assert(all(diff(points(:, 1)) > 0), 'Nonincreasing %s timestamps.', key);
    rec.Data.(key) = points;
end
[rec.T40, rec.Bracket40] = upwardCrossing(rec.Data.speed_kph, 40, -Inf);
[rec.T75, rec.Bracket75] = upwardCrossing(rec.Data.speed_kph, 75, rec.T40);
[rec.TTarget, rec.BracketTarget] = upwardCrossing(rec.Data.speed_kph, target, rec.T40);
assert(all(isfinite([rec.T40 rec.T75 rec.TTarget])), 'Required crossings are missing.');
rec.TimeDefinition = 'ESP32 receive time, seconds; zero at interpolated upward 40 crossing';
end

function [row, rec] = compareRecording(rec, simSpeed, simRPM)
row.Recording = string(rec.Name);
row.Target_kph = rec.Target;
row.Measured40to75_s = rec.T75 - rec.T40;
row.Simulation40to75_s = interp1(simSpeed.Data(:), simSpeed.Time(:), 75, 'linear');
row.Difference40to75_s = row.Simulation40to75_s - row.Measured40to75_s;
row.Measured40toTarget_s = rec.TTarget - rec.T40;
row.Simulation40toTarget_s = interp1(simSpeed.Data(:), simSpeed.Time(:), rec.Target, 'linear');
row.Difference40toTarget_s = row.Simulation40toTarget_s - row.Measured40toTarget_s;
row.TargetSamplingLower_s = rec.BracketTarget(1) - rec.Bracket40(2);
row.TargetSamplingUpper_s = rec.BracketTarget(2) - rec.Bracket40(1);

speed = rec.Data.speed_kph;
mask = speed(:, 1) >= rec.T40 & speed(:, 1) <= rec.T75;
nativeTime = speed(mask, 1) - rec.T40;
residual = interp1(simSpeed.Time(:), simSpeed.Data(:), nativeTime, 'linear') - speed(mask, 2);
assert(all(isfinite(residual)));
row.NativeSpeedSamples40to75 = numel(residual);
row.SpeedRMSE40to75_kph = sqrt(mean(residual.^2));
row.SpeedMaxAbsError40to75_kph = max(abs(residual));
row.SpeedMeanError40to75_kph = mean(residual);
rec.SpeedResidual = [nativeTime, residual];

rpm = rec.Data.rpm;
mask = rpm(:, 1) >= rec.T40 & rpm(:, 1) <= rec.T75;
nativeTime = rpm(mask, 1) - rec.T40;
rpmResidual = interp1(simRPM.Time(:), simRPM.Data(:), nativeTime, 'linear') - rpm(mask, 2);
row.RPMTimeRMSE40to75_rpm = sqrt(mean(rpmResidual.^2));
reportedSpeed = interp1(speed(:, 1), speed(:, 2), rpm(mask, 1), 'linear');
modelRPMAtSpeed = interp1(simSpeed.Data(:), simRPM.Data(:), reportedSpeed, 'linear');
assert(all(isfinite([rpmResidual; modelRPMAtSpeed])));
row.RPMKinematicRMSE40to75_rpm = sqrt(mean((modelRPMAtSpeed - rpm(mask, 2)).^2));
rec.RPMVersusSpeed = [reportedSpeed, rpm(mask, 2)];

throttle = rec.Data.throttle_pct;
mask = throttle(:, 1) >= rec.T40 & throttle(:, 1) <= rec.T75;
assert(any(mask), 'No throttle samples in the primary interval.');
row.ThrottleMin40to75_pct = min(throttle(mask, 2));
row.ThrottleMax40to75_pct = max(throttle(mask, 2));
row.HighThrottleReference_pct = max(throttle(:, 2));
% Descriptive plateau screen, not proof of mechanically calibrated full throttle.
row.SteadyHighThrottle40to75 = ...
    row.ThrottleMin40to75_pct >= row.HighThrottleReference_pct - 1;
load = rec.Data.load_pct;
mask = load(:, 1) >= rec.T40 & load(:, 1) <= rec.T75;
row.LoadMin40to75_pct = min(load(mask, 2));
row.LoadMax40to75_pct = max(load(mask, 2));
nativeInterval = speed(speed(:, 1) >= rec.Bracket40(1) & ...
    speed(:, 1) <= rec.Bracket75(2), 1);
row.MaxSpeedGap40to75_s = max(diff(nativeInterval));
row.SourceCoverageOK = row.MaxSpeedGap40to75_s <= .5;

high = find(throttle(:, 1) <= rec.TTarget & ...
    throttle(:, 2) >= row.HighThrottleReference_pct - 1);
row.ReleaseLowerRelative_s = NaN;
row.ReleaseUpperRelative_s = NaN;
if ~isempty(high)
    j = high(end);
    low = find((1:size(throttle, 1))' > j & ...
        throttle(:, 2) < row.HighThrottleReference_pct - 1, 1);
    if ~isempty(low)
        row.ReleaseLowerRelative_s = throttle(j, 1) - rec.T40;
        row.ReleaseUpperRelative_s = throttle(low, 1) - rec.T40;
    end
end
row.TargetOverlapsReleaseBracket = row.Measured40toTarget_s >= row.ReleaseLowerRelative_s ...
    && row.Measured40toTarget_s <= row.ReleaseUpperRelative_s;
if rec.Target == 80 && row.SteadyHighThrottle40to75 && row.SourceCoverageOK
    row.Role = "PRIMARY 40–75; 40–80 endpoint qualified";
else
    row.Role = "SECONDARY partial / variable throttle";
end
rec.Metrics = row;
end

function [time, bracket] = upwardCrossing(points, level, earliest)
time = NaN;
bracket = [NaN NaN];
for k = 1:size(points, 1) - 1
    a = points(k, :);
    b = points(k + 1, :);
    if a(2) < level && b(2) >= level
        candidate = a(1) + (level - a(2)) * (b(1) - a(1)) / (b(2) - a(2));
        if candidate >= earliest
            time = candidate;
            bracket = [a(1) b(1)];
            return
        end
    end
end
end

function [speedFigure, rpmFigure] = makeFigures(results)
speedFigure = figure('Name', 'RE650 validation — speed and timing', ...
    'NumberTitle', 'off', 'Position', [80 80 1150 900]);
ax = axes(speedFigure);
hold(ax, 'on');
modelLine = plot(ax, results.SimulationSpeed.Time, results.SimulationSpeed.Data, ...
    'LineWidth', 2.2);
modelLine.SeriesIndex = 1;
labels = "Simulation: frozen baseline";
for k = 1:numel(results.Recordings)
    rec = results.Recordings{k};
    s = rec.Data.speed_kph;
    mask = s(:, 1) >= rec.T40 - .5 & s(:, 1) <= rec.TTarget + .5;
    p = plot(ax, s(mask, 1) - rec.T40, s(mask, 2), '.-', 'LineWidth', 1.2, 'MarkerSize', 10);
    p.SeriesIndex = k + 1;
    labels(end + 1) = string(rec.Name) + ": original samples"; %#ok<AGROW>
end
yline(ax, 75, ':', 'Primary comparison ends at 75 km/h', 'HandleVisibility', 'off');
yline(ax, 80, '--', '80 km/h endpoint', 'HandleVisibility', 'off');
xline(ax, 0, ':', '40 km/h alignment', 'HandleVisibility', 'off');
xlabel(ax, 'Time relative to the upward 40 km/h crossing (s)');
ylabel(ax, 'Speed (km/h)');
title(ax, 'RE650: baseline prediction and recorded attempts');
subtitle(ax, 'Score 40–75; retain 40–80 with sampling and release uncertainty');
xlim(ax, [-.5 4.55]);
ylim(ax, [35 83]);
ax.YTick = 35:1:83;
ax.FontSize = 9;
ax.GridAlpha = .12;
grid(ax, 'on');
legend(ax, labels, 'Location', 'southeast');
exportgraphics(speedFigure, fullfile(results.OutputFolder, 'speed_comparison.png'), 'Resolution', 180);
savefig(speedFigure, fullfile(results.OutputFolder, 'speed_comparison.fig'));

rpmFigure = figure('Name', 'RE650 validation — RPM and gearing', ...
    'NumberTitle', 'off', 'Position', [120 120 1050 680]);
ax = axes(rpmFigure);
hold(ax, 'on');
p = plot(ax, results.SimulationSpeed.Data, results.SimulationRPM.Data, 'LineWidth', 2);
p.SeriesIndex = 1;
for k = 1:numel(results.Recordings)
    rec = results.Recordings{k};
    p = plot(ax, rec.RPMVersusSpeed(:, 1), rec.RPMVersusSpeed(:, 2), '.', 'MarkerSize', 12);
    p.SeriesIndex = k + 1;
end
xlabel(ax, 'Reported vehicle speed (km/h)');
ylabel(ax, 'Engine speed (rpm)');
title(ax, 'Third-gear kinematic comparison, 40–75 km/h');
subtitle(ax, 'Measured RPM paired with time-interpolated original speed; no radius fitting');
xlim(ax, [40 75]);
grid(ax, 'on');
legend(ax, labels, 'Location', 'northwest');
exportgraphics(rpmFigure, fullfile(results.OutputFolder, 'rpm_comparison.png'), 'Resolution', 180);
savefig(rpmFigure, fullfile(results.OutputFolder, 'rpm_comparison.fig'));
end

function writeReport(results)
lines = ["# RE650 validation baseline comparison"; ""; ...
    "No calibration or plant-parameter changes were made."; ...
    "The main comparison uses original acquired speed/RPM samples over 40–75 km/h."; ...
    "Measured CSVs are read for analysis; no measured SDI run is created or reimported."; ""; ...
    "| Recording | Role | Measured 40–75 | Simulation 40–75 | Measured 40–target | Simulation 40–target |"; ...
    "|---|---|---:|---:|---:|---:|"];
for k = 1:height(results.Metrics)
    r = results.Metrics(k, :);
    lines(end + 1) = sprintf('| %s | %s | %.3f s | %.3f s | %.3f s (to %g) | %.3f s |', ...
        r.Recording, r.Role, r.Measured40to75_s, r.Simulation40to75_s, ...
        r.Measured40toTarget_s, r.Target_kph, r.Simulation40toTarget_s); %#ok<AGROW>
end
lines = [lines; ""; ...
    "## How to interpret the results"; ""; ...
    "- O0017 and O0020 are primary candidates when the acquired throttle samples remain within one percentage point of their observed high plateau and speed coverage has no gaps above 0.5 s."; ...
    "- These are descriptive data-quality screens. They do not prove calibrated full throttle, true vehicle speed or a validation pass."; ...
    "- O0009 is secondary: it reaches 78 rather than 80 and has variable throttle. Its 40–75 metrics are shown but excluded from primary calibration claims."; ...
    "- 40–80 is retained as a separate endpoint metric. A release bracket identifies the last high-throttle and next low-throttle samples; its overlap with the endpoint is flagged."; ...
    "- The sampling-only timing bounds in validation_metrics.csv use the source samples bracketing the crossings. They are not confidence intervals and omit ECU latency, clock bias and speed calibration error."; ...
    "- Speed RMSE is evaluated at original speed sample times. RPMTimeRMSE also includes the acceleration-timing difference; RPMKinematicRMSE checks RPM against measured speed separately."; ...
    "- Calculated load is a condition check only. No engine-torque value is inferred from load_pct or throttle_pct."; ...
    "- The roughly 5 Hz speed samples are integer km/h. The dense plotting exports are deliberately not used as independent measurements."; ...
    "- Pre/post context is displayed but not scored against a plant that starts at 40 and stops at 80."; ...
    "- A match after tuning on one run would be calibration. Independent validation must use another run under matched known conditions."; ""; ...
    "## Reproduce"; ""; ...
    "Open RE650_Acceleration.slx with no unsaved changes. Open run_re650_validation.m and press Run, or call results = run_re650_validation."; ...
    "Every execution creates a new dated result folder. Existing recordings, earlier results and measured SDI runs are preserved."; ...
    "The baseline folder contains a saved-diagram snapshot and the actual parameter snapshot; validation_results.mat contains the comparison data."; ...
    "Speed/RPM figures are saved as editable .fig files and PNG previews, and are left open in MATLAB."; ""; ...
    "Status: preliminary baseline comparison; no pass/fail tolerance has been chosen and no model-validity claim is made."];
writelines(lines, fullfile(results.OutputFolder, 'VALIDATION_REPORT.md'));
end

function digest = fileSHA256(path)
stream = fopen(path, 'rb');
assert(stream ~= -1, 'Cannot read %s', path);
cleanup = onCleanup(@() fclose(stream));
bytes = fread(stream, Inf, '*uint8');
engine = java.security.MessageDigest.getInstance('SHA-256');
engine.update(bytes);
digest = lower(reshape(dec2hex(typecast(engine.digest(), 'uint8'), 2).', 1, []));
end
