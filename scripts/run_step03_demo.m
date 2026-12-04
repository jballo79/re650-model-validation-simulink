function [summary, out] = run_step03_demo()
%RUN_STEP03_DEMO Simulate the draft third-gear longitudinal model.
%   summary = run_step03_demo() prints the nominal simulation results.
%   [summary, out] also returns the logged signals in out.logsout.
%   All results are simulated, with assumed torque and road-load parameters.
%   This function does not read vehicle logs or calibrate the model.

re650_assert_model_source('RE650_Step03_Longitudinal');
in = Simulink.SimulationInput('RE650_Step03_Longitudinal');
out = sim(in);

speed = out.logsout.get('Speed_kmh').Values;
acceleration = out.logsout.get('Acceleration_mps2').Values;
rpm = out.logsout.get('Engine_rpm').Values;
airDrag = out.logsout.get('Air_drag_N').Values;
resistance = out.logsout.get('Resistance_N').Values;
parameters = getVariable( ...
    get_param('RE650_Step03_Longitudinal', 'ModelWorkspace'), 'RE');

summary.initialSpeed_kmh = speed.Data(1);
summary.finalSpeed_kmh = speed.Data(end);
summary.simulatedDuration_s = speed.Time(end) - speed.Time(1);
summary.targetReached = speed.Data(end) >= parameters.targetSpeed_kmh - 1e-5;
summary.elapsedToTarget_s = NaN;
if summary.targetReached
    summary.elapsedToTarget_s = summary.simulatedDuration_s;
end
summary.engineTorque_Nm = out.logsout.get('Engine_torque_Nm').Values.Data(1);
summary.driveForce_N = out.logsout.get('Drive_force_N').Values.Data(1);
summary.initialAirDrag_N = airDrag.Data(1);
summary.finalAirDrag_N = airDrag.Data(end);
summary.rollingResistance_N = ...
    out.logsout.get('Rolling_resistance_N').Values.Data(1);
summary.gradeResistance_N = ...
    out.logsout.get('Grade_resistance_N').Values.Data(1);
summary.initialResistance_N = resistance.Data(1);
summary.finalResistance_N = resistance.Data(end);
summary.initialAcceleration_mps2 = acceleration.Data(1);
summary.finalAcceleration_mps2 = acceleration.Data(end);
summary.initialRpm = rpm.Data(1);
summary.finalRpm = rpm.Data(end);

fprintf('UNVALIDATED SIMULATION: assumed engine torque and road loads.\n');
fprintf('Speed: %.3f -> %.3f km/h over %.6f s\n', ...
    summary.initialSpeed_kmh, summary.finalSpeed_kmh, summary.simulatedDuration_s);
if summary.targetReached
    fprintf('Target speed reached. Simulated elapsed time: %.6f s\n', ...
        summary.elapsedToTarget_s);
else
    fprintf('Target speed not reached. No time-to-target is reported.\n');
end
fprintf('Drive force: %.3f N; rolling force: %.3f N; grade force: %.3f N\n', ...
    summary.driveForce_N, summary.rollingResistance_N, summary.gradeResistance_N);
fprintf('Air drag: %.3f -> %.3f N\n', ...
    summary.initialAirDrag_N, summary.finalAirDrag_N);
fprintf('Total resistance: %.3f -> %.3f N\n', ...
    summary.initialResistance_N, summary.finalResistance_N);
fprintf('Acceleration: %.3f -> %.3f m/s^2\n', ...
    summary.initialAcceleration_mps2, summary.finalAcceleration_mps2);
fprintf('Predicted engine rpm: %.1f -> %.1f\n', ...
    summary.initialRpm, summary.finalRpm);
end
