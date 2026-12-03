classdef test_scripts_run < matlab.unittest.TestCase
%TEST_SCRIPTS_RUN  Integration tests: every analysis runs end-to-end from an
%   unrelated folder, writes fresh outputs, and is reproducible.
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

    methods
        function files = freshOutputs(tc, files)
            % Delete expected outputs first, so the test only passes if the
            % script really writes them (not because old copies exist).
            for k = 1:numel(files)
                files{k} = fullfile(tc.root, files{k});
                if isfile(files{k}), delete(files{k}); end
            end
        end
    end

    methods (Test)
        function singleTurbineAnalysisRuns(tc)
            files = tc.freshOutputs({'results/processed_data.csv', ...
                'images/plot1_time_series.png', 'images/plot2_rpm_vs_power.png', ...
                'images/plot3_voltage_vs_current.png', 'images/plot4_current_utilisation.png'});
            run_by_name('wind_turbine_analysis');
            for k = 1:numel(files)
                tc.verifyTrue(isfile(files{k}), files{k});
            end
            T = readtable(files{1});
            tc.verifyEqual(height(T), 61);
            tc.verifyEqual(T.CurrentUtilisation_pct, 100 * T.Current_A / 0.8, 'AbsTol', 1e-9);
        end

        function multiTurbineSimulationRunsAndIsPhysical(tc)
            files = tc.freshOutputs({'results/multi_turbine_results.csv', ...
                'images/multi_turbine_individual.png', 'images/multi_turbine_total.png', ...
                'images/multi_turbine_stacked.png'});
            run_by_name('multi_turbine_simulation');
            for k = 1:numel(files)
                tc.verifyTrue(isfile(files{k}), files{k});
            end
            T = readtable(files{1});
            tc.verifyEqual(height(T), 61);
            P = T{:, {'Turbine1_W', 'Turbine2_W', 'Turbine3_W', 'Turbine4_W'}};
            tc.verifyEqual(sum(P, 2), T.Total_Power_W, 'AbsTol', 1e-9);
            tc.verifyGreaterThanOrEqual(P, 0);
            % Turbine 3 (largest rotor, strongest wind) must out-produce Turbine 1
            tc.verifyGreaterThan(mean(P(:, 3)), mean(P(:, 1)));
        end

        function multiTurbineSimulationIsReproducible(tc)
            f = fullfile(tc.root, 'results', 'multi_turbine_results.csv');
            run_by_name('multi_turbine_simulation');
            a = readtable(f);
            run_by_name('multi_turbine_simulation');
            b = readtable(f);
            tc.verifyEqual(a, b);
        end

        function scenarioAnalysisRunsAndRanksSensibly(tc)
            files = tc.freshOutputs({'results/scenario_summary.csv', ...
                'images/scenario_comparison.png', 'images/power_vs_rpm_detailed.png', ...
                'images/stability_heatmap.png'});
            run_by_name('advanced_analysis_multiturbine');
            for k = 1:numel(files)
                tc.verifyTrue(isfile(files{k}), files{k});
            end
            S = readtable(files{1}, 'TextType', 'string');
            tc.verifyEqual(height(S), 4);
            imb = S.Imbalance_pct;
            % Matched turbines must be the most balanced; worst case the least
            tc.verifyEqual(S.Scenario(imb == min(imb)), "Matched turbines");
            tc.verifyEqual(S.Scenario(imb == max(imb)), "Worst case");
            % Efficiency can never exceed Cp x eta_gen = 28 %
            tc.verifyLessThanOrEqual(S.Efficiency_pct, 28 + 1e-9);
            % Averaged over many runs, matched turbines fluctuate least and the
            % worst case most (equal turbines average out turbulence better)
            cv = S.GridCVmean_pct;
            tc.verifyEqual(S.Scenario(cv == min(cv)), "Matched turbines");
            tc.verifyEqual(S.Scenario(cv == max(cv)), "Worst case");
        end
    end
end

function run_by_name(script_name)
% Call the script by name (it is on the path via PathFixture) so it runs
% from the temporary working folder - unlike run(), which would cd into
% the script's own folder. Running inside this function also isolates the
% script's "clear" from the test's workspace.
    eval(script_name);
end
