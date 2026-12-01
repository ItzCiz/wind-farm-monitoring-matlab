classdef test_scripts_run < matlab.unittest.TestCase
%TEST_SCRIPTS_RUN  Integration tests: every analysis runs end-to-end from an
%   unrelated folder, writes its expected outputs, and is reproducible.
%   Note: these regenerate the figures in images/ and the CSVs in results/.

    properties
        root
    end

    methods (TestClassSetup)
        function setup(tc)
            tc.root = fileparts(fileparts(mfilename('fullpath')));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(tc.root, 'matlab')));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(tc.root, 'matlab', 'lib')));
            % Run from a temporary folder to prove scripts don't depend on the current folder
            tc.applyFixture(matlab.unittest.fixtures.WorkingFolderFixture);
        end
    end

    methods (TestMethodTeardown)
        function closeFigures(~)
            close all force;
        end
    end

    methods (Test)
        function singleTurbineAnalysisRuns(tc)
            run_isolated(fullfile(tc.root, 'matlab', 'wind_turbine_analysis.m'));
            tc.verifyTrue(isfile(fullfile(tc.root, 'results', 'processed_data.csv')));
            for f = {'plot1_time_series', 'plot2_rpm_vs_power', 'plot3_voltage_vs_current', 'plot4_current_utilisation'}
                tc.verifyTrue(isfile(fullfile(tc.root, 'images', [f{1} '.png'])), f{1});
            end
            T = readtable(fullfile(tc.root, 'results', 'processed_data.csv'));
            tc.verifyEqual(height(T), 61);
            tc.verifyEqual(T.CurrentUtilisation_pct, 100 * T.Current_A / 0.8, 'AbsTol', 1e-9);
        end

        function multiTurbineSimulationRunsAndIsPhysical(tc)
            run_isolated(fullfile(tc.root, 'matlab', 'multi_turbine_simulation.m'));
            T = readtable(fullfile(tc.root, 'results', 'multi_turbine_results.csv'));
            tc.verifyEqual(height(T), 61);
            P = T{:, {'Turbine1_W', 'Turbine2_W', 'Turbine3_W', 'Turbine4_W'}};
            tc.verifyEqual(sum(P, 2), T.Total_Power_W, 'AbsTol', 1e-9);
            tc.verifyGreaterThanOrEqual(P, 0);
            % Turbine 3 (largest rotor, strongest wind) must out-produce Turbine 1
            tc.verifyGreaterThan(mean(P(:, 3)), mean(P(:, 1)));
        end

        function multiTurbineSimulationIsReproducible(tc)
            f = fullfile(tc.root, 'results', 'multi_turbine_results.csv');
            run_isolated(fullfile(tc.root, 'matlab', 'multi_turbine_simulation.m'));
            a = readtable(f);
            run_isolated(fullfile(tc.root, 'matlab', 'multi_turbine_simulation.m'));
            b = readtable(f);
            tc.verifyEqual(a, b);
        end

        function scenarioAnalysisRunsAndRanksSensibly(tc)
            run_isolated(fullfile(tc.root, 'matlab', 'advanced_analysis_multiturbine.m'));
            S = readtable(fullfile(tc.root, 'results', 'scenario_summary.csv'), 'TextType', 'string');
            tc.verifyEqual(height(S), 4);
            imb = S.Imbalance_pct;
            % Matched turbines must be the most balanced; worst case the least
            tc.verifyEqual(S.Scenario(imb == min(imb)), "Matched turbines");
            tc.verifyEqual(S.Scenario(imb == max(imb)), "Worst case");
            % Efficiency can never exceed Cp x eta_gen = 28 %
            tc.verifyLessThanOrEqual(S.Efficiency_pct, 28 + 1e-9);
        end
    end
end

function run_isolated(script_file)
% Scripts begin with "clear", so run each inside its own function workspace.
    run(script_file);
end
