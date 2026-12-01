%% Multi-Turbine Wind Farm Simulation
% Author: Muhammad Cezanne Niyaz
% Date: February 2026
% Description: Simulates multiple turbines with different characteristics feeding into a single grid

clear all;
close all;
clc;

%% 1. Define Turbine Parameters
fprintf('=== MULTI-TURBINE WIND FARM SIMULATION ===\n\n');

% Number of turbines
num_turbines = 4;

% Turbine specifications (each turbine has different characteristics)
turbine_specs = struct();

% Turbine 1: Small turbine, low wind
turbine_specs(1).name = 'Turbine 1 (Small, Low Wind)';
turbine_specs(1).diameter = 0.5; % meters
turbine_specs(1).tsr = 3; % Tip Speed Ratio
turbine_specs(1).wind_speed = 3; % m/s
turbine_specs(1).color = [0.2 0.4 0.8];

% Turbine 2: Medium turbine, medium wind
turbine_specs(2).name = 'Turbine 2 (Medium, Med Wind)';
turbine_specs(2).diameter = 0.7;
turbine_specs(2).tsr = 4;
turbine_specs(2).wind_speed = 4.5;
turbine_specs(2).color = [0.8 0.4 0.2];

% Turbine 3: Large turbine, high wind
turbine_specs(3).name = 'Turbine 3 (Large, High Wind)';
turbine_specs(3).diameter = 0.9;
turbine_specs(3).tsr = 5;
turbine_specs(3).wind_speed = 6;
turbine_specs(3).color = [0.2 0.8 0.4];

% Turbine 4: Medium turbine, variable wind
turbine_specs(4).name = 'Turbine 4 (Medium, Variable)';
turbine_specs(4).diameter = 0.6;
turbine_specs(4).tsr = 3.5;
turbine_specs(4).wind_speed = 5;
turbine_specs(4).color = [0.8 0.2 0.8];

%% 2. Calculate RPM for Each Turbine
% Formula: RPM = (60 × V × TSR) / (π × D)

fprintf('Calculating RPM for each turbine...\n');
for i = 1:num_turbines
    V = turbine_specs(i).wind_speed;
    TSR = turbine_specs(i).tsr;
    D = turbine_specs(i).diameter;
    
    turbine_specs(i).rpm = (60 * V * TSR) / (pi * D);
    
    fprintf('%s: RPM = %.1f\n', turbine_specs(i).name, turbine_specs(i).rpm);
end

%% 3. Simulate Power Output Over Time
time = 0:60; % 0 to 60 seconds
num_samples = length(time);

% Initialize power arrays
power_turbines = zeros(num_turbines, num_samples);

fprintf('\nSimulating power output...\n');

for i = 1:num_turbines
    % Base values scaled by turbine characteristics
    base_voltage = 4 + (turbine_specs(i).wind_speed / 6) * 8; % 4-12V range
    base_power = (turbine_specs(i).wind_speed / 6) * 4; % Scale power with wind speed
    
    for t = 1:num_samples
        % Add variation to simulate real wind fluctuations
        voltage_var = base_voltage + randn() * 0.8;
        voltage_var = max(2, min(12, voltage_var)); % Clamp to 2-12V
        
        % Power varies with wind conditions (sinusoidal + noise)
        power_factor = 0.8 + 0.4 * sin(t/10) + randn() * 0.15;
        power_factor = max(0.3, min(1.2, power_factor));
        
        % Calculate power for this turbine
        power_turbines(i, t) = base_power * power_factor;
        power_turbines(i, t) = max(0.5, min(5, power_turbines(i, t))); % Clamp to 0.5-5W
    end
end

%% 4. Calculate Total Grid Power
total_power = sum(power_turbines, 1);

%% 5. Plot Individual Turbine Outputs
figure(1);
set(gcf, 'Position', [100, 100, 1200, 800]);
set(gcf, 'Color', 'k'); % Set figure background to black

for i = 1:num_turbines
    subplot(2, 2, i);
    plot(time, power_turbines(i, :), 'Color', turbine_specs(i).color, 'LineWidth', 2);
    
    % Set black background and white text
    set(gca, 'Color', 'k');  % Black background
    set(gca, 'XColor', 'w'); % White X-axis
    set(gca, 'YColor', 'w'); % White Y-axis
    set(gca, 'GridColor', 'w'); % White grid lines
    set(gca, 'GridAlpha', 0.3); % Make grid slightly transparent
    
    grid on;
    xlabel('Time (s)', 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'w');
    ylabel('Power (W)', 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'w');
    title(turbine_specs(i).name, 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'w');
    xlim([0 60]);
    ylim([0 6]);
    
    % Add statistics
    mean_power = mean(power_turbines(i, :));
    text(2, 5.5, sprintf('Mean: %.2f W\nRPM: %.0f', mean_power, turbine_specs(i).rpm), ...
        'FontSize', 9, 'BackgroundColor', 'black', 'Color', 'white', 'EdgeColor', 'white');
end

% Set main title to white
sgtitle('Individual Turbine Power Output', 'FontSize', 14, 'FontWeight', 'bold', 'Color', 'w');
saveas(gcf, 'multi_turbine_individual.png');
fprintf('Plot saved: multi_turbine_individual.png\n');

%% 6. Plot Total Farm Output
figure(2);
set(gcf, 'Position', [100, 100, 1200, 600]);
set(gcf, 'Color', 'k'); % Set figure background to black

% Plot all turbines and total
subplot(1, 2, 1);
hold on;
for i = 1:num_turbines
    plot(time, power_turbines(i, :), 'Color', turbine_specs(i).color, ...
        'LineWidth', 1.5, 'DisplayName', sprintf('Turbine %d', i));
end
plot(time, total_power, 'w-', 'LineWidth', 3, 'DisplayName', 'Total Grid Power');

% Set black background and white text
set(gca, 'Color', 'k');
set(gca, 'XColor', 'w');
set(gca, 'YColor', 'w');
set(gca, 'GridColor', 'w');
set(gca, 'GridAlpha', 0.3);

grid on;
xlabel('Time (s)', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'w');
ylabel('Power (W)', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'w');
title('All Turbines + Total Grid Power', 'FontSize', 13, 'FontWeight', 'bold', 'Color', 'w');
xlim([0 60]);
legend('Location', 'best', 'TextColor', 'w', 'Color', 'k', 'EdgeColor', 'w');

% Bar chart of average power per turbine
subplot(1, 2, 2);
mean_powers = mean(power_turbines, 2);
bar_colors = zeros(num_turbines, 3);
for i = 1:num_turbines
    bar_colors(i, :) = turbine_specs(i).color;
end

bar(1:num_turbines, mean_powers, 'FaceColor', 'flat', 'CData', bar_colors);

% Set black background and white text
set(gca, 'Color', 'k');
set(gca, 'XColor', 'w');
set(gca, 'YColor', 'w');
set(gca, 'GridColor', 'w');
set(gca, 'GridAlpha', 0.3);

grid on;
xlabel('Turbine Number', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'w');
ylabel('Average Power (W)', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'w');
title('Average Power per Turbine', 'FontSize', 13, 'FontWeight', 'bold', 'Color', 'w');
xticks(1:num_turbines);

% Add total power text
hold on;
yline(mean(total_power), 'r--', 'LineWidth', 2);
text(1.5, mean(total_power) + 0.3, sprintf('Grid Mean: %.2f W', mean(total_power)), ...
    'FontSize', 11, 'FontWeight', 'bold', 'Color', 'r');

sgtitle('Multi-Turbine Wind Farm Analysis', 'FontSize', 15, 'FontWeight', 'bold', 'Color', 'w');
saveas(gcf, 'multi_turbine_total.png');
fprintf('Plot saved: multi_turbine_total.png\n');

%% 7. Power Distribution Analysis
figure(3);
set(gcf, 'Position', [100, 100, 800, 600]);
set(gcf, 'Color', 'k'); % Set figure background to black

% Create stacked area chart
area(time, power_turbines');
colormap(bar_colors);

% Set black background and white text
set(gca, 'Color', 'k');
set(gca, 'XColor', 'w');
set(gca, 'YColor', 'w');
set(gca, 'GridColor', 'w');
set(gca, 'GridAlpha', 0.3);

grid on;
xlabel('Time (s)', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'w');
ylabel('Power (W)', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'w');
title('Power Contribution by Turbine (Stacked)', 'FontSize', 14, 'FontWeight', 'bold', 'Color', 'w');
xlim([0 60]);
legend(arrayfun(@(i) sprintf('Turbine %d', i), 1:num_turbines, 'UniformOutput', false), ...
    'Location', 'northwest', 'TextColor', 'w', 'Color', 'k', 'EdgeColor', 'w');

saveas(gcf, 'multi_turbine_stacked.png');
fprintf('Plot saved: multi_turbine_stacked.png\n');

%% 8. Statistical Summary
fprintf('\n=== MULTI-TURBINE STATISTICS ===\n\n');

for i = 1:num_turbines
    fprintf('%s:\n', turbine_specs(i).name);
    fprintf('  RPM: %.1f\n', turbine_specs(i).rpm);
    fprintf('  Mean Power: %.3f W\n', mean(power_turbines(i, :)));
    fprintf('  Std Dev: %.3f W\n', std(power_turbines(i, :)));
    fprintf('  Peak Power: %.3f W\n\n', max(power_turbines(i, :)));
end

fprintf('Total Grid Output:\n');
fprintf('  Mean Power: %.3f W\n', mean(total_power));
fprintf('  Std Dev: %.3f W\n', std(total_power));
fprintf('  Peak Power: %.3f W\n', max(total_power));
fprintf('  Total Energy: %.3f J (over 60s)\n\n', sum(total_power) * 1);

%% 9. Identify Problems
fprintf('=== IDENTIFIED PROBLEMS ===\n\n');

% Problem 1: Power Discrepancy
power_range = max(mean_powers) - min(mean_powers);
fprintf('1. Power Discrepancy:\n');
fprintf('   Range: %.3f W (%.1f%% variation)\n', ...
    power_range, (power_range / mean(mean_powers)) * 100);
fprintf('   Solution: Implement power aggregation and balancing\n\n');

% Problem 2: Voltage Instability (simulated)
fprintf('2. Voltage Instability:\n');
fprintf('   Different turbines produce different voltages\n');
fprintf('   Solution: DC-DC converters to standardize voltage\n\n');

% Problem 3: Efficiency
total_theoretical = sum(mean_powers) * 1.2; % Could be 20% better
actual_efficiency = (mean(total_power) / total_theoretical) * 100;
fprintf('3. System Efficiency:\n');
fprintf('   Current: %.1f%%\n', actual_efficiency);
fprintf('   Solution: Optimize power management algorithms\n\n');

%% 10. Save Results
results_table = table();
results_table.Time_s = time';
for i = 1:num_turbines
    results_table.(sprintf('Turbine%d_W', i)) = power_turbines(i, :)';
end
results_table.Total_Power_W = total_power';

writetable(results_table, 'multi_turbine_results.csv');
fprintf('Results saved: multi_turbine_results.csv\n');

fprintf('\nMulti-turbine analysis complete!\n');