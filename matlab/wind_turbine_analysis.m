%% Single-Turbine Dataset Analysis
% Author:  Muhammad Cezanne Niyaz
% Created: February 2026 (final-year project) - revised December 2026 (portfolio audit)
%
% Purpose
%   Loads the synthetic single-turbine dataset (time, voltage, current, RPM,
%   power), checks it, plots the main relationships and prints statistics.
%   See datasets/README.md for what this dataset is and its known limitations.
%
% Inputs   datasets/sample_motor_dataset.csv
% Outputs  images/plot1_time_series.png
%          images/plot2_rpm_vs_power.png
%          images/plot3_voltage_vs_current.png
%          images/plot4_current_utilisation.png
%          results/processed_data.csv
%
% Requires MATLAB R2022a or newer.

clear; close all; clc;
addpath(fullfile(fileparts(mfilename('fullpath')), 'lib'));
cfg = setup_paths();

%% 1. Load and validate the dataset
data_file = fullfile(cfg.path.datasets, cfg.dataset.file);
fprintf('Loading dataset: %s\n', data_file);
data = validate_dataset(readtable(data_file));

time    = data.Time_s;
voltage = data.Voltage_V;
current = data.Current_A;
rpm     = data.RPM;
power   = data.Power_W;

fprintf('Dataset loaded: %d samples\n', height(data));
fprintf('Time range:    %.1f to %.1f s\n',  min(time),    max(time));
fprintf('Voltage range: %.2f to %.2f V\n',  min(voltage), max(voltage));
fprintf('Current range: %.3f to %.3f A\n',  min(current), max(current));
fprintf('RPM range:     %.1f to %.1f\n',    min(rpm),     max(rpm));
fprintf('Power range:   %.3f to %.3f W\n\n', min(power),  max(power));

%% 2. Plot 1: voltage, current and power over time
fig1 = new_figure('Time series', [1200 800]);
series = {voltage, 'Voltage (V)', 'Voltage vs Time', [0.00 0.45 0.74]; ...
          current, 'Current (A)', 'Current vs Time', [0.85 0.33 0.10]; ...
          power,   'Power (W)',   'Power vs Time',   [0.47 0.67 0.19]};
for k = 1:3
    ax = subplot(3, 1, k);
    plot(ax, time, series{k, 1}, 'Color', series{k, 4}, 'LineWidth', 2);
    style_axes(ax, 'Time (s)', series{k, 2}, series{k, 3});
    xlim(ax, [time(1) time(end)]);
end
sgtitle(fig1, 'Wind Turbine Performance Over Time', 'FontWeight', 'bold');
save_figure(fig1, cfg.path.images, 'plot1_time_series.png');

%% 3. Plot 2: power vs RPM
fig2 = new_figure('Power vs RPM', [850 600]);
ax = axes(fig2);
scatter(ax, rpm, power, 50, 'filled', 'MarkerFaceColor', [0.00 0.45 0.74], 'DisplayName', 'Data points');
hold(ax, 'on');

p         = polyfit(rpm, power, 2);                 % 2nd-order trend line
rpm_fit   = linspace(min(rpm), max(rpm), 100);
plot(ax, rpm_fit, polyval(p, rpm_fit), 'r-', 'LineWidth', 2, 'DisplayName', 'Quadratic fit');

R        = corrcoef(rpm, power);
r        = R(1, 2);
residual = power - polyval(p, rpm);
r2_fit   = 1 - sum(residual.^2) / sum((power - mean(power)).^2);

style_axes(ax, 'RPM', 'Power (W)', 'Power vs RPM');
legend(ax, 'Location', 'northwest');
text(ax, 0.98, 0.04, sprintf('Pearson r = %.3f\nQuadratic fit R^2 = %.3f', r, r2_fit), ...
    'Units', 'normalized', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom', ...
    'Color', 'k', 'FontSize', 11, 'BackgroundColor', 'w', 'EdgeColor', [0.6 0.6 0.6]);
save_figure(fig2, cfg.path.images, 'plot2_rpm_vs_power.png');

%% 4. Plot 3: current vs voltage, coloured by power
fig3 = new_figure('Current vs voltage', [850 600]);
ax = axes(fig3);
scatter(ax, voltage, current, 50, power, 'filled');
colormap(ax, parula);
cb = colorbar(ax);
cb.Label.String = 'Power (W)';
style_axes(ax, 'Voltage (V)', 'Current (A)', 'Current vs Voltage (coloured by power)');
save_figure(fig3, cfg.path.images, 'plot3_voltage_vs_current.png');

%% 5. Plot 4: current utilisation
% Previously labelled "efficiency" and computed as P / (V * 0.8 A). Because
% the dataset satisfies P = V * I, that expression equals I / 0.8 A - i.e. the
% share of the generator's rated current in use, not an energy efficiency.
% (True efficiency needs wind speed, which this dataset does not contain.)
% The old formula gave 7 values slightly above 100% because P and V*I are
% rounded separately in the CSV; I / 0.8 A does not. Current is pinned at the
% 0.8 A rating in 20 of the 61 samples (see datasets/README.md).
I_rated     = cfg.dataset.I_rated;
utilisation = 100 * current / I_rated;
mean_util   = mean(utilisation);

fig4 = new_figure('Current utilisation', [850 600]);
ax = axes(fig4);
plot(ax, time, utilisation, 'LineWidth', 2, 'Color', [0.00 0.45 0.74], 'DisplayName', 'Current utilisation');
hold(ax, 'on');
yline(ax, mean_util, 'r--', 'LineWidth', 2, 'DisplayName', sprintf('Mean = %.1f%%', mean_util));
yline(ax, 100, 'k:', 'LineWidth', 1, 'DisplayName', 'Rated current');
style_axes(ax, 'Time (s)', sprintf('Current utilisation (%% of %.1f A rating)', I_rated), ...
    'Current Utilisation Over Time');
ylim(ax, [0 max(105, ceil(max(utilisation)))]);
legend(ax, 'Location', 'best');
save_figure(fig4, cfg.path.images, 'plot4_current_utilisation.png');

%% 6. Statistical summary
fprintf('\n=== STATISTICAL SUMMARY ===\n\n');
summary_rows = {'Voltage (V)', voltage; 'Current (A)', current; 'RPM', rpm; ...
                'Power (W)', power; 'Current utilisation (%)', utilisation};
for k = 1:size(summary_rows, 1)
    x = summary_rows{k, 2};
    fprintf('%s:\n  Mean %.3f | Std %.3f | Min %.3f | Max %.3f\n', ...
        summary_rows{k, 1}, mean(x), std(x), min(x), max(x));
end
energy_J = trapz(time, power);
fprintf('\nEnergy over %.0f-%.0f s: %.2f J (trapezoidal integration)\n', time(1), time(end), energy_J);
fprintf('Pearson r (RPM vs power): %.3f\n', r);
fprintf('Samples at the %.1f A current rating: %d of %d\n\n', I_rated, ...
    sum(abs(current - I_rated) < 1e-9), numel(current));

%% 7. Save processed data
output_table = table(time, voltage, current, rpm, power, utilisation, ...
    'VariableNames', {'Time_s', 'Voltage_V', 'Current_A', 'RPM', 'Power_W', 'CurrentUtilisation_pct'});
out_file = fullfile(cfg.path.results, 'processed_data.csv');
writetable(output_table, out_file);
fprintf('Processed data saved: %s\n', out_file);
fprintf('\nAnalysis complete.\n');
