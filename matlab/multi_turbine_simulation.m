%% Multi-Turbine Wind Farm Simulation
% Author:  Muhammad Cezanne Niyaz
% Created: February 2026 (final-year project) - revised December 2026 (portfolio audit)
%
% Purpose
%   Simulates four small wind turbines with different rotor diameters,
%   tip-speed ratios and mean wind speeds feeding one shared DC bus, and
%   quantifies the three research problems: power imbalance between
%   turbines, voltage mismatch on the bus, and conversion efficiency.
%
% Inputs   turbine definitions and physics parameters in project_config.m
% Outputs  images/multi_turbine_individual.png
%          images/multi_turbine_total.png
%          images/multi_turbine_stacked.png
%          results/multi_turbine_results.csv  (time, per-turbine power, total)
%
% Model    see lib/turbine_model.m  (P = 0.5*rho*A*v^3 * Cp * eta_gen)
% Requires MATLAB R2022a or newer.

clear; close all; clc;
addpath(fullfile(fileparts(mfilename('fullpath')), 'lib'));
cfg = setup_paths();
rng(cfg.seed);                               % reproducible results

fprintf('=== MULTI-TURBINE WIND FARM SIMULATION ===\n\n');

%% 1. Turbine definitions (from project_config.m)
farm         = cfg.farm;
num_turbines = numel(farm);
D      = [farm.D]';
TSR    = [farm.TSR]';
v_mean = [farm.v]';
colors = vertcat(farm.color);
t      = cfg.wind.t;

%% 2. Simulate wind and turbine response
v   = wind_profile(v_mean, t, cfg.wind);     % [turbines x time] wind speed
out = turbine_model(D, TSR, v, cfg.phys);    % power, RPM, voltage, current

% RPM at the mean wind speed (the original project's headline RPM values)
nominal     = turbine_model(D, TSR, v_mean, cfg.phys);
rpm_nominal = nominal.rpm;
for i = 1:num_turbines
    fprintf('%-34s D = %.1f m, TSR = %.1f, wind = %.1f m/s -> RPM = %.1f\n', ...
        farm(i).name, D(i), TSR(i), v_mean(i), rpm_nominal(i));
end

%% 3. DC bus aggregation and metrics
power_turbines = out.P_elec;                 % [W], turbines x time
total_power    = sum(power_turbines, 1);     % power delivered to the bus at each instant
m = farm_metrics(out.P_elec, out.P_wind, out.voltage, cfg.wind.dt);

%% 4. Plot individual turbine outputs
fig1 = new_figure('Individual turbine output', [1200 800]);
y_max = max(1.1 * max(power_turbines, [], 'all'), eps);   % avoid ylim([0 0]) if nothing generates
for i = 1:num_turbines
    ax = subplot(2, 2, i);
    plot(ax, t, power_turbines(i, :), 'Color', colors(i, :), 'LineWidth', 2);
    style_axes(ax, 'Time (s)', 'Electrical power (W)', farm(i).name);
    xlim(ax, [t(1) t(end)]);
    ylim(ax, [0 y_max]);
    text(ax, 0.02, 0.95, sprintf('Mean: %.2f W\nRPM (mean wind): %.0f', ...
        m.turbine_mean_W(i), rpm_nominal(i)), 'Units', 'normalized', ...
        'VerticalAlignment', 'top', 'FontSize', 9, 'BackgroundColor', 'w', 'EdgeColor', [0.6 0.6 0.6]);
end
sgtitle(fig1, 'Individual Turbine Power Output', 'FontWeight', 'bold');
save_figure(fig1, cfg.path.images, 'multi_turbine_individual.png');

%% 5. Plot total farm output
fig2 = new_figure('Total farm output', [1200 550]);

ax = subplot(1, 2, 1);
hold(ax, 'on');
for i = 1:num_turbines
    plot(ax, t, power_turbines(i, :), 'Color', colors(i, :), 'LineWidth', 1.5, ...
        'DisplayName', sprintf('Turbine %d', i));
end
plot(ax, t, total_power, 'k-', 'LineWidth', 2.5, 'DisplayName', 'Total grid power');
style_axes(ax, 'Time (s)', 'Electrical power (W)', 'All turbines + total grid power');
xlim(ax, [t(1) t(end)]);
legend(ax, 'Location', 'best');

ax = subplot(1, 2, 2);
bar(ax, 1:num_turbines, m.turbine_mean_W, 'FaceColor', 'flat', 'CData', colors);
style_axes(ax, 'Turbine number', 'Average power (W)', 'Average power per turbine');
xticks(ax, 1:num_turbines);
% The grid mean is far larger than any single bar, so it is shown in the
% subtitle rather than as a line that would stretch this axis.
subtitle(ax, sprintf('Grid mean: %.2f W  |  imbalance: %.1f%%', m.grid_mean_W, m.imbalance_pct));

sgtitle(fig2, 'Multi-Turbine Wind Farm Analysis', 'FontWeight', 'bold');
save_figure(fig2, cfg.path.images, 'multi_turbine_total.png');

%% 6. Stacked contribution chart
fig3 = new_figure('Stacked contribution', [900 600]);
ax = axes(fig3);
h = area(ax, t, power_turbines');
for i = 1:num_turbines
    h(i).FaceColor = colors(i, :);           % colormap() has no effect on area plots
end
style_axes(ax, 'Time (s)', 'Electrical power (W)', 'Power Contribution by Turbine (Stacked)');
xlim(ax, [t(1) t(end)]);
legend(ax, arrayfun(@(i) sprintf('Turbine %d', i), 1:num_turbines, 'UniformOutput', false), ...
    'Location', 'northwest');
save_figure(fig3, cfg.path.images, 'multi_turbine_stacked.png');

%% 7. Statistical summary
fprintf('\n=== MULTI-TURBINE STATISTICS ===\n\n');
for i = 1:num_turbines
    fprintf('%s:\n', farm(i).name);
    fprintf('  Mean power:   %.3f W\n', m.turbine_mean_W(i));
    fprintf('  Std dev:      %.3f W\n', std(power_turbines(i, :)));
    fprintf('  Peak power:   %.3f W\n', max(power_turbines(i, :)));
    fprintf('  Mean voltage: %.2f V\n\n', mean(out.voltage(i, :)));
end

fprintf('Total grid output:\n');
fprintf('  Mean power:   %.3f W\n', m.grid_mean_W);
fprintf('  Peak power:   %.3f W\n', max(total_power));
fprintf('  Energy:       %.1f J over %g s (trapezoidal)\n\n', m.energy_J, t(end) - t(1));

%% 8. Research problems, quantified
fprintf('=== RESEARCH PROBLEMS ===\n\n');
fprintf('1. Power imbalance between turbines: %.1f%% (coefficient of variation of mean power)\n', ...
    m.imbalance_pct);
fprintf('   Solution: implement power aggregation and balancing\n\n');
fprintf('2. Voltage mismatch on the shared bus: %.2f V between highest and lowest turbine\n', ...
    m.voltage_spread_V);
fprintf('   Grid fluctuation over time: %.1f%% (CV of total power), max ramp %.2f W/s\n', ...
    m.grid_cv_pct, m.max_ramp_Wps);
fprintf('   Solution: DC-DC converters to standardise each turbine''s voltage\n\n');
fprintf('3. Conversion efficiency: %.1f%% of wind power became electricity\n', m.efficiency_pct);
fprintf('   (fixed by the assumptions Cp = %.2f and generator efficiency = %.2f;\n', ...
    cfg.phys.Cp, cfg.phys.eta_gen);
fprintf('    lower only when a turbine is below the %.1f m/s cut-in speed)\n', cfg.phys.v_cutin);
fprintf('   Solution: optimise power management algorithms (e.g. maximum power point tracking)\n\n');

%% 9. Save results
results_table = table(t', 'VariableNames', {'Time_s'});
for i = 1:num_turbines
    results_table.(sprintf('Turbine%d_W', i)) = power_turbines(i, :)';
end
results_table.Total_Power_W = total_power';

results_file = fullfile(cfg.path.results, 'multi_turbine_results.csv');
writetable(results_table, results_file);
fprintf('Results saved: %s\n', results_file);
fprintf('\nMulti-turbine analysis complete.\n');
