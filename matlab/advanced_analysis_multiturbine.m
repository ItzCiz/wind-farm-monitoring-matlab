%% Advanced Multi-Turbine Scenario Analysis
% Author:  Muhammad Cezanne Niyaz
% Created: March 2026 (final-year project) - revised December 2026 (portfolio audit)
%
% Purpose
%   Runs four wind-farm configurations through the same physics model and
%   compares them on power imbalance, grid fluctuation, ramp rate and bus
%   voltage mismatch:
%     1. Different sizes   - same wind, rotor diameter varies
%     2. Different winds   - same rotor, wind speed varies
%     3. Matched turbines  - four identical turbines
%     4. Worst case        - size and wind both vary widely
%
% Inputs   scenario table and physics parameters in project_config.m
% Outputs  images/scenario_comparison.png
%          images/power_vs_rpm_detailed.png
%          images/stability_heatmap.png
%          results/scenario_summary.csv
%
% Requires MATLAB R2022a or newer.

clear; close all; clc;
addpath(fullfile(fileparts(mfilename('fullpath')), 'lib'));
cfg = setup_paths();
rng(cfg.seed);

fprintf('=== ADVANCED MULTI-TURBINE SCENARIO ANALYSIS ===\n\n');

scenarios     = cfg.scenarios;
num_scenarios = numel(scenarios);
names         = {scenarios.name};
t             = cfg.wind.t;
results       = cell(num_scenarios, 1);   % per-scenario simulation outputs
stats         = struct([]);               % per-scenario metrics

%% 1. Simulate every scenario with the same model
for s = 1:num_scenarios
    spec  = scenarios(s).turbines;        % rows: [D, TSR, v_mean]
    v     = wind_profile(spec(:, 3), t, cfg.wind);
    out   = turbine_model(spec(:, 1), spec(:, 2), v, cfg.phys);
    out.v = v;
    results{s} = out;

    m = farm_metrics(out.P_elec, out.P_wind, out.voltage, cfg.wind.dt);
    if s == 1, stats = m; else, stats(s) = m; end

    nominal = turbine_model(spec(:, 1), spec(:, 2), spec(:, 3), cfg.phys);
    fprintf('Scenario %d - %s\n', s, names{s});
    fprintf('  RPM range (mean wind):  %.0f - %.0f\n', min(nominal.rpm), max(nominal.rpm));
    fprintf('  Mean grid power:        %.2f W\n', m.grid_mean_W);
    fprintf('  Power imbalance:        %.1f %%\n', m.imbalance_pct);
    fprintf('  Grid fluctuation (CV):  %.1f %%\n', m.grid_cv_pct);
    fprintf('  Max ramp:               %.2f W/s\n', m.max_ramp_Wps);
    fprintf('  Bus voltage spread:     %.2f V\n', m.voltage_spread_V);
    fprintf('  Efficiency:             %.1f %%\n\n', m.efficiency_pct);
end

%% 2. Average grid fluctuation over many random runs
% One 60 s run is too short to compare fluctuation between scenarios: the random
% turbulence changes the answer from run to run. So each scenario is repeated
% and the average is used in the charts and conclusions below.
num_runs = cfg.wind.num_runs;
cv_runs  = zeros(num_runs, num_scenarios);
for s = 1:num_scenarios
    spec = scenarios(s).turbines;
    for k = 1:num_runs
        v   = wind_profile(spec(:, 3), t, cfg.wind);
        out = turbine_model(spec(:, 1), spec(:, 2), v, cfg.phys);
        m   = farm_metrics(out.P_elec, out.P_wind, out.voltage, cfg.wind.dt);
        cv_runs(k, s) = m.grid_cv_pct;
    end
end
cv_mean = mean(cv_runs, 1);

%% 3. Scenario comparison chart
fig1 = new_figure('Scenario comparison', [1400 900]);
panels = { ...
    [stats.imbalance_pct],    'Power imbalance (%)',          'Imbalance between turbines'; ...
    [stats.grid_mean_W],      'Mean grid power (W)',          'Total grid power'; ...
    cv_mean,                  'Grid fluctuation, CV (%)',     sprintf('Fluctuation of total power (mean of %d runs)', num_runs); ...
    [stats.voltage_spread_V], 'Bus voltage spread (V)',       'Voltage mismatch on the bus'};
bar_color = [0.00 0.45 0.74];
for k = 1:size(panels, 1)
    ax = subplot(2, 2, k);
    bar(ax, panels{k, 1}, 'FaceColor', bar_color);
    style_axes(ax, '', panels{k, 2}, panels{k, 3});
    xticklabels(ax, names);
    xtickangle(ax, 30);
end
eff = [stats.efficiency_pct];
sgtitle(fig1, sprintf(['Multi-Turbine Scenario Comparison  ' ...
    '(efficiency %.2f-%.2f%%, set mainly by Cp x generator efficiency)'], ...
    min(eff), max(eff)), 'FontWeight', 'bold');
save_figure(fig1, cfg.path.images, 'scenario_comparison.png');

%% 4. Power vs RPM for every scenario, with the model curve
% Each turbine follows its own curve P(v) and RPM(v). The dashed line shows
% the model prediction for that turbine as wind speed varies, so the
% scatter can be read against physics rather than a fitted polynomial.
fig2 = new_figure('Power vs RPM', [1300 900]);
max_turbines   = max(cellfun(@(x) size(x, 1), {scenarios.turbines}));
turbine_colors = lines(max_turbines);    % works for any number of turbines
grid_rows = ceil(num_scenarios / 2);      % 2 columns, as many rows as needed
for s = 1:num_scenarios
    ax = subplot(grid_rows, 2, s);
    hold(ax, 'on');
    out  = results{s};
    spec = scenarios(s).turbines;
    for i = 1:size(spec, 1)
        scatter(ax, out.rpm(i, :), out.P_elec(i, :), 18, turbine_colors(i, :), 'filled', ...
            'MarkerFaceAlpha', 0.6, 'HandleVisibility', 'off');
        v_curve = linspace(0, max(out.v(i, :)), 100);
        curve   = turbine_model(spec(i, 1), spec(i, 2), v_curve, cfg.phys);
        plot(ax, curve.rpm, curve.P_elec, '--', 'Color', turbine_colors(i, :), 'LineWidth', 1.2, ...
            'DisplayName', sprintf('T%d: D=%.1f m, v=%.1f m/s', i, spec(i, 1), spec(i, 3)));
    end
    style_axes(ax, 'RPM', 'Electrical power (W)', sprintf('Scenario %d: %s', s, names{s}));
    legend(ax, 'Location', 'southoutside', 'NumColumns', 2, 'FontSize', 8);
end
sgtitle(fig2, 'Power vs RPM by Scenario (dots = simulation, dashed = model curve)', 'FontWeight', 'bold');
save_figure(fig2, cfg.path.images, 'power_vs_rpm_detailed.png');

%% 5. Stability heatmap
% Every column is "higher = worse", normalised to the worst scenario (= 1),
% so one colour scale reads the same way across all metrics.
metric_names = {'Power imbalance', 'Grid fluctuation (mean CV)', 'Max ramp rate', 'Bus voltage spread'};
M = [[stats.imbalance_pct]', cv_mean', [stats.max_ramp_Wps]', [stats.voltage_spread_V]'];
M_norm = M ./ max(M, [], 1);

fig3 = new_figure('Stability heatmap', [1000 650]);
ax = axes(fig3);
imagesc(ax, M_norm, [0 1]);
colormap(ax, parula);
cb = colorbar(ax);
cb.Label.String = 'Relative to worst scenario (1 = worst)';
set(ax, 'XTick', 1:numel(metric_names), 'XTickLabel', metric_names, ...
        'YTick', 1:num_scenarios, 'YTickLabel', names, 'FontSize', 11);
xtickangle(ax, 20);
title(ax, 'Grid Stability Metrics (normalised, higher = worse)', 'FontWeight', 'bold');
for r = 1:num_scenarios
    for c = 1:numel(metric_names)
        % dark text on light cells, light text on dark cells
        if M_norm(r, c) > 0.6, txt_color = 'k'; else, txt_color = 'w'; end
        text(ax, c, r, sprintf('%.2f', M_norm(r, c)), 'HorizontalAlignment', 'center', ...
            'Color', txt_color, 'FontWeight', 'bold', 'FontSize', 11);
    end
end
save_figure(fig3, cfg.path.images, 'stability_heatmap.png');

%% 6. Conclusions - computed from the results, never hard-coded
imb  = [stats.imbalance_pct];
gcv  = [stats.grid_cv_pct];
pmw  = [stats.grid_mean_W];
[~, most_balanced]  = min(imb);
[~, least_balanced] = max(imb);
[~, highest_output] = max(pmw);
[~, steadiest]      = min(cv_mean);

fprintf('=== CONCLUSIONS (computed) ===\n\n');
fprintf('Most balanced turbines:  %s (imbalance %.1f%%)\n', names{most_balanced},  imb(most_balanced));
fprintf('Least balanced turbines: %s (imbalance %.1f%%)\n', names{least_balanced}, imb(least_balanced));
fprintf('Highest grid output:     %s (%.2f W)\n', names{highest_output}, pmw(highest_output));
fprintf('Steadiest on average:    %s (mean CV %.1f%% over %d runs)\n', ...
    names{steadiest}, cv_mean(steadiest), num_runs);
fprintf('\nAverage grid fluctuation over %d runs:\n', num_runs);
for s = 1:num_scenarios
    fprintf('  %-18s %.1f%% (std %.1f)', names{s}, cv_mean(s), std(cv_runs(:, s)));
    if s ~= steadiest
        fprintf('  - %s was steadier in %.0f%% of runs', names{steadiest}, ...
            100 * mean(cv_runs(:, steadiest) < cv_runs(:, s)));
    end
    fprintf('\n');
end
fprintf(['Most of the fluctuation comes from the gust shared by all turbines. Independent\n' ...
         'turbulence averages out better when the turbines are equal, so matching helps a little.\n']);

%% 7. Save summary table
summary = table(names', imb', pmw', gcv', cv_mean', [stats.max_ramp_Wps]', [stats.voltage_spread_V]', ...
    [stats.efficiency_pct]', 'VariableNames', {'Scenario', 'Imbalance_pct', 'GridMean_W', ...
    'GridCV_pct', 'GridCVmean_pct', 'MaxRamp_Wps', 'VoltageSpread_V', 'Efficiency_pct'});
summary_file = fullfile(cfg.path.results, 'scenario_summary.csv');
writetable(summary, summary_file);
fprintf('\nSummary saved: %s\n', summary_file);
fprintf('\n=== ADVANCED ANALYSIS COMPLETE ===\n');
