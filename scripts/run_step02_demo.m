function summary = run_step02_demo()
%RUN_STEP02_DEMO Run the five-second force-to-speed teaching example.
%   This example uses 302 N drive force, zero resistance and 302 kg mass.
%   The analytical reference is v(t) = 40 + 3.6*t, with speed in km/h.
%   This checks the teaching model; it is not validation against bike data.

re650_assert_model_source('RE650_Step02_ForceToSpeed');
in = Simulink.SimulationInput('RE650_Step02_ForceToSpeed');
out = sim(in);

speed = out.logsout.get('Speed_kmh').Values;
acceleration = out.logsout.get('Acceleration_mps2').Values;
expectedSpeed_kmh = 40 + 3.6 * speed.Time;

summary.initialSpeed_kmh = speed.Data(1);
summary.finalSpeed_kmh = speed.Data(end);
summary.duration_s = speed.Time(end);
summary.maxSpeedError_kmh = max(abs(speed.Data - expectedSpeed_kmh));
summary.maxAccelerationError_mps2 = max(abs(acceleration.Data - 1));

assert(abs(summary.duration_s - 5) < 1e-10, ...
    'Expected a five-second teaching simulation.');
assert(summary.maxSpeedError_kmh < 1e-4, ...
    'Speed differs from the constant-acceleration reference.');
assert(summary.maxAccelerationError_mps2 < 1e-10, ...
    'Acceleration differs from the expected 1 m/s^2.');

fprintf('TEACHING EXAMPLE: not real motorcycle data.\n');
fprintf('Speed: %.3f -> %.3f km/h in %.3f s\n', ...
    summary.initialSpeed_kmh, summary.finalSpeed_kmh, summary.duration_s);
fprintf('Maximum speed error against analytical reference: %.3g km/h\n', ...
    summary.maxSpeedError_kmh);
fprintf('Maximum acceleration error against 1 m/s^2: %.3g m/s^2\n', ...
    summary.maxAccelerationError_mps2);
end
