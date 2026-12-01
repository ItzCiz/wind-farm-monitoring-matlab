classdef test_metrics < matlab.unittest.TestCase
%TEST_METRICS  Checks for lib/farm_metrics.m and lib/validate_dataset.m.

    methods (TestClassSetup)
        function addProjectPaths(tc)
            root = fileparts(fileparts(mfilename('fullpath')));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'matlab')));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'matlab', 'lib')));
        end
    end

    methods (Test)
        function identicalTurbinesHaveZeroImbalance(tc)
            P = repmat([1 2 3 2 1], 4, 1);
            m = farm_metrics(P, 10 * P, ones(4, 5), 1);
            tc.verifyEqual(m.imbalance_pct, 0, 'AbsTol', 1e-12);
            tc.verifyEqual(m.voltage_spread_V, 0, 'AbsTol', 1e-12);
        end

        function imbalanceIsCoefficientOfVariation(tc)
            P = [1 1; 2 2; 3 3];                   % turbine means 1, 2, 3 -> std 1, mean 2
            m = farm_metrics(P, 10 * P, ones(3, 2), 1);
            tc.verifyEqual(m.imbalance_pct, 50, 'AbsTol', 1e-12);
        end

        function constantTotalHasZeroFluctuationAndRamp(tc)
            P = [1 2 3; 3 2 1];                    % total is 4 at every step
            m = farm_metrics(P, 10 * P, ones(2, 3), 1);
            tc.verifyEqual(m.grid_mean_W, 4);
            tc.verifyEqual(m.grid_cv_pct, 0, 'AbsTol', 1e-12);
            tc.verifyEqual(m.max_ramp_Wps, 0, 'AbsTol', 1e-12);
        end

        function rampUsesSampleTime(tc)
            P = [0 4 4];                           % jump of 4 W in one sample
            m = farm_metrics(P, 10 * P + 1, ones(1, 3), 2);
            tc.verifyEqual(m.max_ramp_Wps, 2);     % 4 W / 2 s
        end

        function efficiencyIsElectricalOverWind(tc)
            P_wind = [10 20; 30 40];
            m = farm_metrics(0.28 * P_wind, P_wind, ones(2, 2), 1);
            tc.verifyEqual(m.efficiency_pct, 28, 'AbsTol', 1e-12);
        end

        function modelEfficiencyEqualsCpTimesEta(tc)
            % Through the real model: when every turbine is above cut-in,
            % efficiency must equal Cp x eta_gen exactly.
            cfg = project_config();
            v   = 5 + rand(2, 10);                      % 5-6 m/s, always above cut-in
            out = turbine_model([0.5; 1.0], [4; 4], v, cfg.phys);
            m   = farm_metrics(out.P_elec, out.P_wind, out.voltage, 1);
            tc.verifyEqual(m.efficiency_pct, 100 * cfg.phys.Cp * cfg.phys.eta_gen, 'AbsTol', 1e-9);
        end

        function modelEfficiencyDropsBelowCutIn(tc)
            cfg = project_config();
            v   = [5 5 5 1 1 1];                        % half the time below cut-in
            out = turbine_model(1.0, 4, v, cfg.phys);
            m   = farm_metrics(out.P_elec, out.P_wind, out.voltage, 1);
            tc.verifyLessThan(m.efficiency_pct, 100 * cfg.phys.Cp * cfg.phys.eta_gen);
        end

        function singleSampleGivesNaNRamp(tc)
            m = farm_metrics([1; 2], [10; 20], [1; 1], 1);
            tc.verifyTrue(isnan(m.max_ramp_Wps));
        end

        function energyUsesTrapezoidRule(tc)
            P = [0 2 4];                           % area of the triangle-ish shape = 4 J
            m = farm_metrics(P, 10 * P + 1, ones(1, 3), 1);
            tc.verifyEqual(m.energy_J, 4, 'AbsTol', 1e-12);
        end

        function noGenerationGivesNaNNotError(tc)
            m = farm_metrics(zeros(2, 3), ones(2, 3), zeros(2, 3), 1);
            tc.verifyTrue(isnan(m.imbalance_pct));
            tc.verifyTrue(isnan(m.grid_cv_pct));
        end

        function validateDatasetAcceptsBothNamingStyles(tc)
            T = table([0;1], [5;6], [0.1;0.2], [500;600], [0.5;1.2], ...
                'VariableNames', {'Time', 'Voltage', 'Current', 'RPM', 'Power'});
            T = validate_dataset(T);
            tc.verifyEqual(T.Properties.VariableNames, {'Time_s', 'Voltage_V', 'Current_A', 'RPM', 'Power_W'});
        end

        function validateDatasetRejectsMissingColumn(tc)
            T = table([0;1], [5;6], 'VariableNames', {'Time_s', 'Voltage_V'});
            tc.verifyError(@() validate_dataset(T), 'validate_dataset:missingColumn');
        end

        function validateDatasetRejectsNegativeValues(tc)
            T = table([0;1], [5;-6], [0.1;0.2], [500;600], [0.5;1.2], ...
                'VariableNames', {'Time_s', 'Voltage_V', 'Current_A', 'RPM', 'Power_W'});
            tc.verifyError(@() validate_dataset(T), 'validate_dataset:negativeValues');
        end

        function validateDatasetRejectsMissingValues(tc)
            T = table([0;1], [5;NaN], [0.1;0.2], [500;600], [0.5;1.2], ...
                'VariableNames', {'Time_s', 'Voltage_V', 'Current_A', 'RPM', 'Power_W'});
            tc.verifyError(@() validate_dataset(T), 'validate_dataset:missingValues');
        end
    end
end
