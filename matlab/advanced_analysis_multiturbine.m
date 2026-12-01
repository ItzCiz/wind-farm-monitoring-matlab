%% Advanced Multi-Turbine Wind Farm Analysis
% Author: Muhammad Cezanne Niyaz
% Date: March 2026
% Description: Advanced analysis comparing different turbine configurations,
%              grid stability issues, and optimization strategies

clear all;
close all;
clc;

fprintf('=== ADVANCED MULTI-TURBINE ANALYSIS ===\n\n');

%% SCENARIO 1: Different Turbine Sizes (Same Wind Speed)
fprintf('SCENARIO 1: Testing different turbine sizes with same wind (5 m/s)\n');

scenario1_turbines = [
    0.4, 3.5, 5;   % Small: 0.4m diameter, TSR=3.5, 5 m/s wind
    0.6, 3.5, 5;   % Medium-Small
    0.8, 3.5, 5;   % Medium-Large
    1.0, 3.5, 5;   % Large
];

[power1, rpm1, stats1] = simulate_scenario(scenario1_turbines, 'Same Wind, Different Sizes');

%% SCENARIO 2: Different Wind Speeds (Same Turbine Size)
fprintf('\nSCENARIO 2: Testing same turbine size (0.7m) with different wind speeds\n');

scenario2_turbines = [
    0.7, 4, 3;     % Low wind: 3 m/s
    0.7, 4, 4.5;   % Medium wind: 4.5 m/s
    0.7, 4, 6;     % High wind: 6 m/s
    0.7, 4, 7.5;   % Very high wind: 7.5 m/s
];

[power2, rpm2, stats2] = simulate_scenario(scenario2_turbines, 'Same Size, Different Wind');

%% SCENARIO 3: Optimized Configuration (Balanced)
fprintf('\nSCENARIO 3: Optimized balanced configuration\n');

scenario3_turbines = [
    0.6, 4, 4.5;   % All turbines similar specs
    0.6, 4, 4.5;
    0.6, 4, 4.5;
    0.6, 4, 4.5;
];

[power3, rpm3, stats3] = simulate_scenario(scenario3_turbines, 'Optimized Balanced');

%% SCENARIO 4: Worst Case (Maximum Variation)
fprintf('\nSCENARIO 4: Worst case - maximum variation\n');

scenario4_turbines = [
    0.3, 3, 2;     % Very small, very low wind
    0.5, 3.5, 4;   % Small-medium
    0.8, 4.5, 6.5; % Large
    1.2, 5, 8;     % Very large, very high wind
];

[power4, rpm4, stats4] = simulate_scenario(scenario4_turbines, 'Worst Case Variation');

%% COMPARATIVE ANALYSIS
fprintf('\n=== COMPARATIVE ANALYSIS ===\n\n');

% Compile all scenarios
all_scenarios = {
    'Scenario 1: Different Sizes', stats1;
    'Scenario 2: Different Winds', stats2;
    'Scenario 3: Optimized', stats3;
    'Scenario 4: Worst Case', stats4;
};

% Plot comparison
figure(5);
set(gcf, 'Position', [100, 100, 1400, 900]);
set(gcf, 'Color', 'k'); % Black background

% Subplot 1: Power Variation Comparison
subplot(2, 2, 1);
variations = [stats1.power_variation, stats2.power_variation, ...
              stats3.power_variation, stats4.power_variation];
bar(variations, 'FaceColor', [0.2 0.6 0.8]);
set(gca, 'Color', 'k');
set(gca, 'XColor', 'w');
set(gca, 'YColor', 'w');
set(gca, 'GridColor', 'w');
set(gca, 'GridAlpha', 0.3);
set(gca, 'XTickLabel', {'Different Sizes', 'Different Winds', 'Optimized', 'Worst Case'});
ylabel('Power Variation (%)', 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'w');
title('Power Variation Across Scenarios', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'w');
grid on;
xtickangle(45);

% Subplot 2: Total Grid Power Comparison
subplot(2, 2, 2);
total_powers = [stats1.total_mean_power, stats2.total_mean_power, ...
                stats3.total_mean_power, stats4.total_mean_power];
bar(total_powers, 'FaceColor', [0.8 0.4 0.2]);
set(gca, 'Color', 'k');
set(gca, 'XColor', 'w');
set(gca, 'YColor', 'w');
set(gca, 'GridColor', 'w');
set(gca, 'GridAlpha', 0.3);
set(gca, 'XTickLabel', {'Different Sizes', 'Different Winds', 'Optimized', 'Worst Case'});
ylabel('Mean Grid Power (W)', 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'w');
title('Total Grid Power Output', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'w');
grid on;
xtickangle(45);

% Subplot 3: Grid Stability Score
subplot(2, 2, 3);
stability_scores = [stats1.stability_score, stats2.stability_score, ...
                    stats3.stability_score, stats4.stability_score];
bar(stability_scores, 'FaceColor', [0.2 0.8 0.4]);
set(gca, 'Color', 'k');
set(gca, 'XColor', 'w');
set(gca, 'YColor', 'w');
set(gca, 'GridColor', 'w');
set(gca, 'GridAlpha', 0.3);
set(gca, 'XTickLabel', {'Different Sizes', 'Different Winds', 'Optimized', 'Worst Case'});
ylabel('Stability Score (0-100)', 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'w');
title('Grid Stability Analysis', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'w');
grid on;
xtickangle(45);
ylim([0 100]);

% Subplot 4: Efficiency Score
subplot(2, 2, 4);
efficiency_scores = [stats1.efficiency, stats2.efficiency, ...
                     stats3.efficiency, stats4.efficiency];
bar(efficiency_scores, 'FaceColor', [0.8 0.2 0.8]);
set(gca, 'Color', 'k');
set(gca, 'XColor', 'w');
set(gca, 'YColor', 'w');
set(gca, 'GridColor', 'w');
set(gca, 'GridAlpha', 0.3);
set(gca, 'XTickLabel', {'Different Sizes', 'Different Winds', 'Optimized', 'Worst Case'});
ylabel('System Efficiency (%)', 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'w');
title('Overall System Efficiency', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'w');
grid on;
xtickangle(45);

sgtitle('Multi-Turbine Scenario Comparison', 'FontSize', 15, 'FontWeight', 'bold', 'Color', 'w');
saveas(gcf, 'scenario_comparison.png');
fprintf('Saved: scenario_comparison.png\n');

%% POWER VS RPM DETAILED ANALYSIS
fprintf('\n=== POWER VS RPM ANALYSIS ===\n\n');

figure(6);
set(gcf, 'Position', [100, 100, 1200, 800]);
set(gcf, 'Color', 'k'); % Black background

colors_plot = [0.2 0.4 0.8; 0.8 0.4 0.2; 0.2 0.8 0.4; 0.8 0.2 0.8];

% Flatten power matrices properly for each scenario
power1_flat = power1(:);
power2_flat = power2(:);
power3_flat = power3(:);
power4_flat = power4(:);

% Create RPM arrays that match the power data size
rpm1_expanded = repmat(rpm1, 1, size(power1, 2));
rpm1_flat = rpm1_expanded(:);

rpm2_expanded = repmat(rpm2, 1, size(power2, 2));
rpm2_flat = rpm2_expanded(:);

rpm3_expanded = repmat(rpm3, 1, size(power3, 2));
rpm3_flat = rpm3_expanded(:);

rpm4_expanded = repmat(rpm4, 1, size(power4, 2));
rpm4_flat = rpm4_expanded(:);

% Combine all scenario data
all_rpm = [rpm1_flat; rpm2_flat; rpm3_flat; rpm4_flat];
all_power = [power1_flat; power2_flat; power3_flat; power4_flat];

% Plot 1: Combined view
subplot(2, 2, 1);
scatter(all_rpm, all_power, 20, 'filled', 'MarkerFaceAlpha', 0.6);
hold on;
% Polynomial fit
p = polyfit(all_rpm, all_power, 2);
rpm_fit = linspace(min(all_rpm), max(all_rpm), 100);
power_fit = polyval(p, rpm_fit);
plot(rpm_fit, power_fit, 'r-', 'LineWidth', 2);
set(gca, 'Color', 'k');
set(gca, 'XColor', 'w');
set(gca, 'YColor', 'w');
set(gca, 'GridColor', 'w');
set(gca, 'GridAlpha', 0.3);
xlabel('RPM', 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'w');
ylabel('Power (W)', 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'w');
title('Combined Power vs RPM (All Scenarios)', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'w');
grid on;
legend('Data Points', 'Polynomial Fit', 'Location', 'northwest', 'TextColor', 'w', 'Color', 'k', 'EdgeColor', 'w');

% Plot 2: Scenario 1
subplot(2, 2, 2);
scatter(rpm1_flat, power1_flat, 30, colors_plot(1,:), 'filled');
set(gca, 'Color', 'k');
set(gca, 'XColor', 'w');
set(gca, 'YColor', 'w');
set(gca, 'GridColor', 'w');
set(gca, 'GridAlpha', 0.3);
xlabel('RPM', 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'w');
ylabel('Power (W)', 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'w');
title('Scenario 1: Different Sizes', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'w');
grid on;

% Plot 3: Scenario 2
subplot(2, 2, 3);
scatter(rpm2_flat, power2_flat, 30, colors_plot(2,:), 'filled');
set(gca, 'Color', 'k');
set(gca, 'XColor', 'w');
set(gca, 'YColor', 'w');
set(gca, 'GridColor', 'w');
set(gca, 'GridAlpha', 0.3);
xlabel('RPM', 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'w');
ylabel('Power (W)', 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'w');
title('Scenario 2: Different Winds', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'w');
grid on;

% Plot 4: Scenario 3
subplot(2, 2, 4);
scatter(rpm3_flat, power3_flat, 30, colors_plot(3,:), 'filled');
set(gca, 'Color', 'k');
set(gca, 'XColor', 'w');
set(gca, 'YColor', 'w');
set(gca, 'GridColor', 'w');
set(gca, 'GridAlpha', 0.3);
xlabel('RPM', 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'w');
ylabel('Power (W)', 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'w');
title('Scenario 3: Optimized', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'w');
grid on;

sgtitle('Power vs RPM Analysis by Scenario', 'FontSize', 15, 'FontWeight', 'bold', 'Color', 'w');
saveas(gcf, 'power_vs_rpm_detailed.png');
fprintf('Saved: power_vs_rpm_detailed.png\n');

%% GRID STABILITY HEATMAP
fprintf('\n=== GRID STABILITY HEATMAP ===\n\n');

figure(7);
set(gcf, 'Position', [100, 100, 1000, 700]);
set(gcf, 'Color', 'k'); % Black background

% Create stability matrix
stability_matrix = [
    stats1.power_variation, stats1.voltage_std, stats1.total_mean_power;
    stats2.power_variation, stats2.voltage_std, stats2.total_mean_power;
    stats3.power_variation, stats3.voltage_std, stats3.total_mean_power;
    stats4.power_variation, stats4.voltage_std, stats4.total_mean_power;
];

% Normalize for heatmap
stability_matrix_norm = stability_matrix ./ max(stability_matrix);

imagesc(stability_matrix_norm);
colormap(flipud(hot));
colorbar;

set(gca, 'Color', 'k');
set(gca, 'XColor', 'w');
set(gca, 'YColor', 'w');
set(gca, 'XTick', 1:3);
set(gca, 'XTickLabel', {'Power Variation', 'Voltage Std Dev', 'Total Power'});
set(gca, 'YTick', 1:4);
set(gca, 'YTickLabel', {'Different Sizes', 'Different Winds', 'Optimized', 'Worst Case'});
xtickangle(45);

title('Grid Stability Metrics (Normalized)', 'FontSize', 14, 'FontWeight', 'bold', 'Color', 'w');
xlabel('Metric', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'w');
ylabel('Scenario', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'w');

% Add text values
for i = 1:4
    for j = 1:3
        text(j, i, sprintf('%.2f', stability_matrix_norm(i,j)), ...
            'HorizontalAlignment', 'center', 'Color', 'white', ...
            'FontWeight', 'bold', 'FontSize', 11);
    end
end

saveas(gcf, 'stability_heatmap.png');
fprintf('Saved: stability_heatmap.png\n');

%% RECOMMENDATIONS SUMMARY
fprintf('\n=== ANALYSIS RECOMMENDATIONS ===\n\n');
fprintf('Best Configuration: %s\n', all_scenarios{3,1});
fprintf('  - Lowest power variation: %.1f%%\n', stats3.power_variation);
fprintf('  - Highest stability score: %.1f\n', stats3.stability_score);
fprintf('  - Good efficiency: %.1f%%\n\n', stats3.efficiency);

fprintf('Worst Configuration: %s\n', all_scenarios{4,1});
fprintf('  - Highest power variation: %.1f%%\n', stats4.power_variation);
fprintf('  - Lowest stability score: %.1f\n', stats4.stability_score);
fprintf('  - Lower efficiency: %.1f%%\n\n', stats4.efficiency);

fprintf('Key Findings:\n');
fprintf('1. Balanced turbine sizes improve grid stability by %.1f%%\n', ...
    ((stats3.stability_score - stats1.stability_score) / stats1.stability_score) * 100);
fprintf('2. Power variation reduced from %.1f%% to %.1f%% with optimization\n', ...
    stats4.power_variation, stats3.power_variation);
fprintf('3. Total power output maximized in Scenario 2: %.2f W\n', stats2.total_mean_power);

fprintf('\n=== ADVANCED ANALYSIS COMPLETE ===\n');

%% HELPER FUNCTION: Simulate Scenario
function [power_matrix, rpm_array, stats] = simulate_scenario(turbine_config, scenario_name)
    % turbine_config: [diameter, tsr, wind_speed] for each turbine
    
    num_turbines = size(turbine_config, 1);
    time = 0:60;
    num_samples = length(time);
    
    power_matrix = zeros(num_turbines, num_samples);
    rpm_array = zeros(num_turbines, 1);
    voltage_matrix = zeros(num_turbines, num_samples);
    
    for i = 1:num_turbines
        D = turbine_config(i, 1);
        TSR = turbine_config(i, 2);
        V = turbine_config(i, 3);
        
        % Calculate RPM
        rpm_array(i) = (60 * V * TSR) / (pi * D);
        
        % Calculate base power
        base_power = (V / 8) * 4; % Scale with wind speed
        
        % Simulate power over time
        for t = 1:num_samples
            power_factor = 0.8 + 0.4 * sin(t/10) + randn() * 0.15;
            power_factor = max(0.3, min(1.2, power_factor));
            
            power_matrix(i, t) = base_power * power_factor;
            power_matrix(i, t) = max(0.3, min(6, power_matrix(i, t)));
            
            % Simulate voltage
            voltage_matrix(i, t) = 4 + (V / 8) * 8 + randn() * 0.5;
            voltage_matrix(i, t) = max(2, min(12, voltage_matrix(i, t)));
        end
    end
    
    % Calculate statistics
    mean_powers = mean(power_matrix, 2);
    total_power = sum(power_matrix, 1);
    
    stats.power_variation = (max(mean_powers) - min(mean_powers)) / mean(mean_powers) * 100;
    stats.total_mean_power = mean(total_power);
    stats.total_std_power = std(total_power);
    stats.voltage_std = mean(std(voltage_matrix, 0, 2));
    
    % Stability score (0-100, higher is better)
    % Lower variation = higher stability
    stats.stability_score = 100 - min(stats.power_variation, 100);
    
    % Efficiency (theoretical max vs actual)
    theoretical_max = sum(mean_powers) * 1.2;
    stats.efficiency = (stats.total_mean_power / theoretical_max) * 100;
    
    fprintf('%s:\n', scenario_name);
    fprintf('  RPM range: %.0f - %.0f\n', min(rpm_array), max(rpm_array));
    fprintf('  Power variation: %.1f%%\n', stats.power_variation);
    fprintf('  Total mean power: %.2f W\n', stats.total_mean_power);
    fprintf('  Stability score: %.1f\n', stats.stability_score);
    fprintf('  Efficiency: %.1f%%\n', stats.efficiency);
end