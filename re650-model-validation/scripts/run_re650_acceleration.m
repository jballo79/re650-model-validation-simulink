function [summary, out, cases] = run_re650_acceleration()
%RUN_RE650_ACCELERATION Compare zero, nominal and exploratory rotating-inertia loads.
%   [summary, out, cases] = run_re650_acceleration() returns the nominal simulation
%   and speed traces for plotting. Temporary overrides are not saved.
%   The nominal case runs last, so the Scopes show its results.
%   Inertia and torque remain unvalidated assumptions for this motorcycle.

re650_assert_model_source('RE650_Acceleration');
if ~bdIsLoaded('RE650_Acceleration')
    in = Simulink.SimulationInput('RE650_Acceleration');
    out = sim(in);
    assert(any(strcmp(who(out), 'logsout')), 'Required signal logging is missing.');
end

cases(1) = run_exploratory_case(0);
cases(3) = run_exploratory_case(40);

in = Simulink.SimulationInput('RE650_Acceleration');
out = sim(in);
parameters = getVariable( ...
    get_param('RE650_Acceleration', 'ModelWorkspace'), 'RE');
rotating = getVariable( ...
    get_param('RE650_Acceleration', 'ModelWorkspace'), 'Rotating');
cases(2) = describe_case(out, rotating.equivalentMass_kg);

speed = out.logsout.get('Speed_kmh').Values;
acceleration = out.logsout.get('Acceleration_mps2').Values;
rotationalLoad = out.logsout.get('Rotational_load_N').Values;
summary.actualMass_kg = parameters.totalMass_kg;
summary.rotationalEquivalentMass_kg = rotating.equivalentMass_kg;
summary.effectiveInertialMass_kg = parameters.totalMass_kg ...
    + rotating.equivalentMass_kg;
summary.zeroInertiaTime_s = cases(1).elapsedToTarget_s;
summary.nominalTime_s = cases(2).elapsedToTarget_s;
summary.exploratory40kgTime_s = cases(3).elapsedToTarget_s;
summary.initialAcceleration_mps2 = acceleration.Data(1);
summary.finalAcceleration_mps2 = acceleration.Data(end);
summary.initialRotationalLoad_N = rotationalLoad.Data(1);
summary.finalRotationalLoad_N = rotationalLoad.Data(end);
summary.rollingResistance_N = ...
    out.logsout.get('Rolling_resistance_N').Values.Data(1);
summary.additionalRotationalEnergy_J = 0.5 * rotating.equivalentMass_kg ...
    * ((speed.Data(end) / 3.6)^2 - (speed.Data(1) / 3.6)^2);

% For this fixed-gear, time-independent force model, elapsed time scales with
% effective inertial mass. This independent relation checks the dynamics.
summary.expectedTimeFromScaling_s = summary.zeroInertiaTime_s ...
    * summary.effectiveInertialMass_kg / summary.actualMass_kg;
summary.massScalingError_s = summary.nominalTime_s ...
    - summary.expectedTimeFromScaling_s;
if isfinite(summary.nominalTime_s) && isfinite(summary.zeroInertiaTime_s)
    assert(abs(summary.massScalingError_s) < 1e-4, ...
        'Elapsed time differs from the fixed-gear inertial-mass scaling law.');
end

fprintf('UNVALIDATED: lumped rotating inertia is an assumed demonstration value.\n');
fprintf('Actual mass %.1f kg; rotational equivalent %.1f kg; acceleration mass %.1f kg\n', ...
    summary.actualMass_kg, summary.rotationalEquivalentMass_kg, ...
    summary.effectiveInertialMass_kg);
fprintf('Time to 80 km/h: zero inertia %.6f s; nominal %.6f s; 40 kg example %.6f s\n', ...
    summary.zeroInertiaTime_s, summary.nominalTime_s, summary.exploratory40kgTime_s);
fprintf('Nominal acceleration: %.3f -> %.3f m/s^2\n', ...
    summary.initialAcceleration_mps2, summary.finalAcceleration_mps2);
fprintf('Rolling resistance remains %.3f N; it uses actual mass only.\n', ...
    summary.rollingResistance_N);
fprintf('Added rotational energy over this speed interval: %.3f J\n', ...
    summary.additionalRotationalEnergy_J);
fprintf('Time-scaling check error: %.3g s\n', summary.massScalingError_s);
end

function result = run_exploratory_case(equivalentMass_kg)
% A local parameter override; sim also loads the model if it is closed.
rotating = getVariable( ...
    get_param('RE650_Acceleration', 'ModelWorkspace'), 'Rotating');
rotating.equivalentMass_kg = equivalentMass_kg;
in = Simulink.SimulationInput('RE650_Acceleration');
in = in.setVariable('Rotating', rotating, ...
    'Workspace', 'RE650_Acceleration');
out = sim(in);
result = describe_case(out, equivalentMass_kg);
end

function result = describe_case(out, equivalentMass_kg)
result.equivalentMass_kg = equivalentMass_kg;
result.speed = out.logsout.get('Speed_kmh').Values;
parameters = getVariable( ...
    get_param('RE650_Acceleration', 'ModelWorkspace'), 'RE');
result.targetReached = result.speed.Data(end) ...
    >= parameters.targetSpeed_kmh - 1e-5;
result.elapsedToTarget_s = NaN;
if result.targetReached
    result.elapsedToTarget_s = result.speed.Time(end) - result.speed.Time(1);
end
end
