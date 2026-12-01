%% Wind Turbine Data Analysis - Main Script
% Author: Muhammad Cezanne Niyaz
% Date: February 2026
% Description: Analyzes simulated wind turbine dataset and generates plots

clear all;
close all;
clc;

%% 1. Load the Dataset
fprintf('Loading dataset...\n');
data = readtable('sample_motor_dataset.csv');

% Extract columns
if ismember('Time_s', data.Properties.VariableNames)
    time = data.Time_s;
    voltage = data.Voltage_V;
    current = data.Current_A;
    rpm = data.RPM;
    power = data.Power_W;
else
    time = data.Time;
    voltage = data.Voltage;
    current = data.Current;
    rpm = data.RPM;
    power = data.Power;
end

fprintf('Dataset loaded successfully!\n');
fprintf('Total data points: %d\n', length(time));
fprintf('Time range: %.1f to %.1f seconds\n', min(time), max(time));
fprintf('Voltage range: %.2f to %.2f V\n', min(voltage), max(voltage));
fprintf('Current range: %.3f to %.3f A\n', min(current), max(current));
fprintf('RPM range: %.1f to %.1f RPM\n', min(rpm), max(rpm));
fprintf('Power range: %.3f to %.3f W\n\n', min(power), max(power));

%% 2. Plot 1: Voltage, Current, and Power vs Time
figure(1);
set(gcf, 'Position', [100, 100, 1200, 800]);

% Voltage subplot
subplot(3,1,1);
plot(time, voltage, 'b-', 'LineWidth', 2);
grid on;
xlabel('Time (s)', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Voltage (V)', 'FontSize', 12, 'FontWeight', 'bold');
title('Voltage vs Time', 'FontSize', 14, 'FontWeight', 'bold');
ylim([0 12]);

% Current subplot
subplot(3,1,2);
plot(time, current, 'r-', 'LineWidth', 2);
grid on;
xlabel('Time (s)', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Current (A)', 'FontSize', 12, 'FontWeight', 'bold');
title('Current vs Time', 'FontSize', 14, 'FontWeight', 'bold');
ylim([0 0.8]);

% Power subplot
subplot(3,1,3);
plot(time, power, 'g-', 'LineWidth', 2);
grid on;
xlabel('Time (s)', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Power (W)', 'FontSize', 12, 'FontWeight', 'bold');
title('Power vs Time', 'FontSize', 14, 'FontWeight', 'bold');
ylim([0 5]);

sgtitle('Wind Turbine Performance Over Time', 'FontSize', 16, 'FontWeight', 'bold');

% Save figure
saveas(gcf, 'plot1_time_series.png');
fprintf('Plot 1 saved: plot1_time_series.png\n');

%% 3. Plot 2: RPM vs Power
figure(2);
set(gcf, 'Position', [100, 100, 800, 600]);

scatter(rpm, power, 50, 'filled', 'MarkerFaceColor', [0.2 0.6 0.8]);
hold on;

% Add trend line
p = polyfit(rpm, power, 2); % 2nd order polynomial fit
rpm_fit = linspace(min(rpm), max(rpm), 100);
power_fit = polyval(p, rpm_fit);
plot(rpm_fit, power_fit, 'r-', 'LineWidth', 2);

grid on;
xlabel('RPM', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Power (W)', 'FontSize', 12, 'FontWeight', 'bold');
title('Power vs RPM', 'FontSize', 14, 'FontWeight', 'bold');
legend('Data Points', 'Polynomial Fit', 'Location', 'northwest');

% Add correlation coefficient
R = corrcoef(rpm, power);
text(min(rpm)+50, max(power)-0.3, sprintf('R = %.3f', R(1,2)), ...
    'FontSize', 11, 'BackgroundColor', 'white');

saveas(gcf, 'plot2_rpm_vs_power.png');
fprintf('Plot 2 saved: plot2_rpm_vs_power.png\n');

%% 4. Plot 3: Voltage vs Current
figure(3);
set(gcf, 'Position', [100, 100, 800, 600]);

scatter(voltage, current, 50, power, 'filled');
colorbar;
colormap('jet');

grid on;
xlabel('Voltage (V)', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Current (A)', 'FontSize', 12, 'FontWeight', 'bold');
title('Current vs Voltage (colored by Power)', 'FontSize', 14, 'FontWeight', 'bold');
clim([0 5]);

saveas(gcf, 'plot3_voltage_vs_current.png');
fprintf('Plot 3 saved: plot3_voltage_vs_current.png\n');

%% 5. Plot 4: Efficiency Analysis
figure(4);
set(gcf, 'Position', [100, 100, 800, 600]);

% Calculate theoretical maximum power (V * I_max)
power_max_theoretical = voltage * 0.8; % Max current is 0.8A
efficiency = (power ./ power_max_theoretical) * 100;

plot(time, efficiency, 'b-', 'LineWidth', 2);
grid on;
xlabel('Time (s)', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Efficiency (%)', 'FontSize', 12, 'FontWeight', 'bold');
title('System Efficiency Over Time', 'FontSize', 14, 'FontWeight', 'bold');
ylim([0 100]);

% Add mean efficiency line
mean_eff = mean(efficiency);
hold on;
yline(mean_eff, 'r--', 'LineWidth', 2);
legend('Efficiency', sprintf('Mean = %.1f%%', mean_eff), 'Location', 'best');

saveas(gcf, 'plot4_efficiency.png');
fprintf('Plot 4 saved: plot4_efficiency.png\n');

%% 6. Statistical Summary
fprintf('\n=== STATISTICAL SUMMARY ===\n\n');

fprintf('Voltage Statistics:\n');
fprintf('  Mean: %.2f V\n', mean(voltage));
fprintf('  Std Dev: %.2f V\n', std(voltage));
fprintf('  Min: %.2f V, Max: %.2f V\n\n', min(voltage), max(voltage));

fprintf('Current Statistics:\n');
fprintf('  Mean: %.3f A\n', mean(current));
fprintf('  Std Dev: %.3f A\n', std(current));
fprintf('  Min: %.3f A, Max: %.3f A\n\n', min(current), max(current));

fprintf('RPM Statistics:\n');
fprintf('  Mean: %.1f RPM\n', mean(rpm));
fprintf('  Std Dev: %.1f RPM\n', std(rpm));
fprintf('  Min: %.1f RPM, Max: %.1f RPM\n\n', min(rpm), max(rpm));

fprintf('Power Statistics:\n');
fprintf('  Mean: %.3f W\n', mean(power));
fprintf('  Std Dev: %.3f W\n', std(power));
fprintf('  Min: %.3f W, Max: %.3f W\n', min(power), max(power));
fprintf('  Total Energy: %.3f J (over 60s)\n\n', sum(power) * 1); % 1 second intervals

fprintf('Efficiency Statistics:\n');
fprintf('  Mean: %.2f%%\n', mean(efficiency));
fprintf('  Std Dev: %.2f%%\n', std(efficiency));
fprintf('  Min: %.2f%%, Max: %.2f%%\n\n', min(efficiency), max(efficiency));

%% 7. Save processed data
output_table = table(time, voltage, current, rpm, power, efficiency, ...
    'VariableNames', {'Time_s', 'Voltage_V', 'Current_A', 'RPM', 'Power_W', 'Efficiency_pct'});
writetable(output_table, 'processed_data.csv');
fprintf('Processed data saved: processed_data.csv\n');

fprintf('\nAnalysis complete!\n');