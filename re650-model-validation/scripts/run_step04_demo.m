function [summary, out] = run_step04_demo()
%RUN_STEP04_DEMO Compare provisional rpm-dependent torque with constant 45 Nm.
%   [summary, out] = run_step04_demo() returns nominal simulation results.
%   A temporary constant-table run is made first, without saving parameter
%   changes. The nominal curve is simulated last so Scopes show that result.
%   All values are unvalidated simulations, not measured motorcycle data.

re650_assert_model_source('RE650_Step04_TorqueCurve');
summary.constant45NmTime_s = constant_torque_reference();
in = Simulink.SimulationInput('RE650_Step04_TorqueCurve');
out = sim(in);

speed = out.logsout.get('Speed_kmh').Values;
torque = out.logsout.get('Engine_torque_Nm').Values;
driveForce = out.logsout.get('Drive_force_N').Values;
acceleration = out.logsout.get('Acceleration_mps2').Values;
parameters = getVariable( ...
    get_param('RE650_Step04_TorqueCurve', 'ModelWorkspace'), 'RE');

summary.initialSpeed_kmh = speed.Data(1);
summary.finalSpeed_kmh = speed.Data(end);
summary.simulatedDuration_s = speed.Time(end) - speed.Time(1);
summary.targetReached = speed.Data(end) >= parameters.targetSpeed_kmh - 1e-5;
summary.elapsedToTarget_s = NaN;
if summary.targetReached
    summary.elapsedToTarget_s = summary.simulatedDuration_s;
end
summary.initialTorque_Nm = torque.Data(1);
summary.finalTorque_Nm = torque.Data(end);
summary.initialDriveForce_N = driveForce.Data(1);
summary.finalDriveForce_N = driveForce.Data(end);
summary.initialAcceleration_mps2 = acceleration.Data(1);
summary.finalAcceleration_mps2 = acceleration.Data(end);
summary.accelerationRange_mps2 = [min(acceleration.Data), max(acceleration.Data)];

fprintf('UNVALIDATED: provisional two-point engine curve, not bike measurements.\n');
fprintf('Constant 45 Nm table reference: %.6f s to target\n', ...
    summary.constant45NmTime_s);
fprintf('Provisional curve: %.3f -> %.3f km/h over %.6f s\n', ...
    summary.initialSpeed_kmh, summary.finalSpeed_kmh, summary.simulatedDuration_s);
if ~summary.targetReached
    fprintf('Target not reached; elapsedToTarget_s is NaN.\n');
end
fprintf('Torque: %.3f -> %.3f Nm\n', ...
    summary.initialTorque_Nm, summary.finalTorque_Nm);
fprintf('Drive force: %.3f -> %.3f N\n', ...
    summary.initialDriveForce_N, summary.finalDriveForce_N);
fprintf('Acceleration: %.3f -> %.3f m/s^2\n', ...
    summary.initialAcceleration_mps2, summary.finalAcceleration_mps2);
end

function elapsed_s = constant_torque_reference()
% Override the new lookup table for one run; leave the saved model unchanged.
model = 'RE650_Step04_TorqueCurve';
% The baseline is constant everywhere, so its nodes need no measured shape.
% Construct it before sim() so the demo also works when the model is closed.
curve = royal_enfield_torque_curve();
curve.engineTorque_Nm = 45 * ones(size(curve.rpm));
in = Simulink.SimulationInput(model);
in = in.setVariable('TorqueMap', curve, 'Workspace', model);
out = sim(in);
speed = out.logsout.get('Speed_kmh').Values;
parameters = getVariable(get_param(model, 'ModelWorkspace'), 'RE');
elapsed_s = NaN;
if speed.Data(end) >= parameters.targetSpeed_kmh - 1e-5
    elapsed_s = speed.Time(end) - speed.Time(1);
end
end
