function fig = plot_re650_inertia_comparison(cases)
%PLOT_RE650_INERTIA_COMPARISON Compare exploratory simulated speed traces.
%   fig = plot_re650_inertia_comparison(cases) plots run_re650_acceleration outputs.
%   With no input, it runs that demonstration first. No files are exported.
%   These curves do not represent measured inertia values or road-test data.

if nargin == 0
    [~, ~, cases] = run_re650_acceleration();
end
fig = figure('Name', 'RE650: assumed rotating-inertia sensitivity', ...
    'Position', [100, 100, 1000, 600]);
ax = axes(fig);
hold(ax, 'on');
for index = 1:numel(cases)
    curve = plot(ax, cases(index).speed.Time, cases(index).speed.Data, ...
        'LineWidth', 2);
    curve.DisplayName = sprintf('%.0f kg equivalent: %.2f s', ...
        cases(index).equivalentMass_kg, cases(index).elapsedToTarget_s);
end
hold(ax, 'off');
xlabel(ax, 'Simulated time from 40 km/h (s)');
ylabel(ax, 'Simulated vehicle speed (km/h)');
title(ax, 'Effect of an assumed rotational acceleration load');
subtitle(ax, 'Exploratory equivalent masses; NOT measured values or uncertainty bounds');
legend(ax, {cases_label(cases(1)), cases_label(cases(2)), cases_label(cases(3))}, ...
    'Location', 'southeast');
grid(ax, 'on');
ylim(ax, [38, 82]);
ax.FontSize = 12;
end

function label = cases_label(item)
label = sprintf('%.0f kg equivalent: %.2f s', ...
    item.equivalentMass_kg, item.elapsedToTarget_s);
end
