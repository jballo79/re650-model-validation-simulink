function fig = plot_step04_torque_curve()
%PLOT_STEP04_TORQUE_CURVE Show the current model's provisional torque function.
%   The two nodes are constructed model inputs, not measured engine points.
%   The plot leaves the MATLAB figure open and does not write any files.

curve = getVariable( ...
    get_param('RE650_Step04_TorqueCurve', 'ModelWorkspace'), 'TorqueMap');
rpm = linspace(2400, 5300, 300);
clippedRpm = min(max(rpm, curve.minimumRpm), curve.maximumRpm);
torque_Nm = interp1(curve.rpm, curve.engineTorque_Nm, clippedRpm, 'linear');

fig = figure('Name', 'Step 4: provisional torque approximation', ...
    'Position', [100, 100, 1000, 600]);
ax = axes(fig);
curveLine = plot(ax, rpm, torque_Nm, 'LineWidth', 2);
hold(ax, 'on');
nodes = plot(ax, curve.rpm, curve.engineTorque_Nm, 'o', ...
    'MarkerSize', 8, 'LineWidth', 1.5);
nodes.SeriesIndex = curveLine.SeriesIndex;
baseline = yline(ax, 45, '--', 'LineWidth', 1.5);
hold(ax, 'off');
xlabel(ax, 'Engine speed (rpm)');
ylabel(ax, 'Approximate engine-side torque (Nm)');
title(ax, 'Provisional full-throttle torque function');
subtitle(ax, 'Two constructed nodes; NOT a measured curve for the 2021 bike');
legend(ax, [curveLine, nodes, baseline], ...
    'Linear approximation with endpoint clipping', ...
    'Constructed model nodes', 'Previous 45 Nm assumption', ...
    'Location', 'northwest');
grid(ax, 'on');
xlim(ax, [2400, 5300]);
ylim(ax, [43, 54]);
ax.FontSize = 12;
end
