function tests = test_re650_project
%TEST_RE650_PROJECT Manual simulation assertions using base MATLAB unit tests.
%   Simulink Test is not required. No vehicle accuracy tolerance is invented.
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
project = open_re650_project();
testCase.TestData.Root = char(project.RootFolder);
[summary, out, cases] = run_re650_acceleration();
testCase.TestData.Summary = summary;
testCase.TestData.Out = out;
testCase.TestData.Cases = cases;
testCase.TestData.Validation = run_re650_validation();
end

function test_embedded_parameter_documentation_matches(testCase)
workspace = get_param('RE650_Acceleration', 'ModelWorkspace');
verifyEqual(testCase, getVariable(workspace, 'RE'), royal_enfield_parameters());
verifyEqual(testCase, getVariable(workspace, 'TorqueMap'), royal_enfield_torque_curve());
verifyEqual(testCase, getVariable(workspace, 'Rotating'), royal_enfield_rotating_inertia());
verifyEqual(testCase, get_param('RE650_Acceleration', 'Dirty'), 'off');
end

function test_constant_force_teaching_reference(testCase)
summary = run_step02_demo();
verifyLessThan(testCase, summary.maxSpeedError_kmh, 1e-4);
verifyLessThan(testCase, summary.maxAccelerationError_mps2, 1e-10);
end

function test_earlier_physics_stages_are_runnable(testCase)
constant = run_step03_demo();
curve = run_step04_demo();
verifyTrue(testCase, constant.targetReached && curve.targetReached);
verifyLessThan(testCase, curve.elapsedToTarget_s, curve.constant45NmTime_s);
verifyGreaterThan(testCase, testCase.TestData.Summary.nominalTime_s, curve.elapsedToTarget_s);
end

function test_inertia_scaling_and_force_balance(testCase)
summary = testCase.TestData.Summary;
cases = testCase.TestData.Cases;
verifyLessThan(testCase, cases(1).elapsedToTarget_s, cases(2).elapsedToTarget_s);
verifyLessThan(testCase, cases(2).elapsedToTarget_s, cases(3).elapsedToTarget_s);
verifyLessThan(testCase, abs(summary.massScalingError_s), 1e-4);
out = testCase.TestData.Out;
assert(any(strcmp(who(out), 'logsout')));
names = string(out.logsout.getElementNames);
verifyTrue(testCase, all(ismember(["Speed_kmh", "Net_force_N", "Acceleration_mps2"], names)));
net = out.logsout.get('Net_force_N').Values.Data;
acceleration = out.logsout.get('Acceleration_mps2').Values.Data;
verifyLessThan(testCase, max(abs(net - summary.effectiveInertialMass_kg*acceleration)), 1e-8);
speed = out.logsout.get('Speed_kmh').Values;
verifyEqual(testCase, speed.Data(1), 40, 'AbsTol', 1e-8);
verifyGreaterThanOrEqual(testCase, speed.Data(end), 80-1e-5);
verifyTrue(testCase, all(diff(speed.Time) > 0) && all(diff(speed.Data) > 0));
velocity = out.logsout.get('Speed_mps').Values;
work = trapz(velocity.Time, net .* velocity.Data);
kineticGain = .5*summary.effectiveInertialMass_kg ...
    * (velocity.Data(end)^2-velocity.Data(1)^2);
verifyLessThan(testCase, abs(work-kineticGain)/kineticGain, 1e-4);
end

function test_recording_times_and_roles(testCase)
metrics = testCase.TestData.Validation.Metrics;
verifyEqual(testCase, metrics.Recording, ["O0009"; "O0017"; "O0020"]);
verifyEqual(testCase, metrics.Measured40to75_s, [3.115; 3.1; 3.2666666667], 'AbsTol', 1e-6);
verifyTrue(testCase, contains(metrics.Role(1), 'SECONDARY'));
verifyTrue(testCase, all(contains(metrics.Role(2:3), 'PRIMARY')));
verifyTrue(testCase, all(metrics.SourceCoverageOK));
verifyTrue(testCase, all(metrics.Difference40to75_s(2:3) > 0));
end

function test_bundled_recordings_are_unchanged(testCase)
folder = fullfile(testCase.TestData.Root, 'data', 'recordings');
hashes = jsondecode(fileread(fullfile(folder, 'SHA256.json')));
names = fieldnames(hashes);
for k = 1:numel(names)
    % jsondecode changes dots in JSON object keys into underscores.
    filename = regexprep(names{k}, '_(CSV|TXT)$', '.$1');
    verifyEqual(testCase, re650_file_hash(fullfile(folder, filename)), hashes.(names{k}));
end
end

function test_only_local_models_and_functions_resolve(testCase)
root = testCase.TestData.Root;
for model = ["RE650_Acceleration", "RE650_Step02_ForceToSpeed", ...
             "RE650_Step03_Longitudinal", "RE650_Step04_TorqueCurve"]
    path = re650_assert_model_source(char(model));
    verifyTrue(testCase, startsWith(string(path), string(root)));
end
for name = ["royal_enfield_parameters", "run_re650_validation", "plot_re650_diagnostics"]
    verifyTrue(testCase, startsWith(string(which(name)), string(root)));
end
end
