classdef test_turbine_model < matlab.unittest.TestCase
%TEST_TURBINE_MODEL  Physics checks for lib/turbine_model.m and lib/wind_profile.m.
%   Run all tests from the repository root with:  runtests('tests')

    properties
        cfg
    end

    methods (TestClassSetup)
        function addProjectPaths(tc)
            root = fileparts(fileparts(mfilename('fullpath')));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'matlab')));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'matlab', 'lib')));
            tc.cfg = project_config();
        end
    end

    methods (Test)
        function rpmMatchesHandCalculation(tc)
            % 60 * 3 m/s * 3 / (pi * 0.5 m) = 343.77 RPM (value quoted in the original report)
            out = turbine_model(0.5, 3, 3, tc.cfg.phys);
            tc.verifyEqual(out.rpm, 343.77, 'AbsTol', 0.01);
        end

        function windPowerMatchesHandCalculation(tc)
            % 0.5 * 1.225 * (pi * 1^2 / 4) * 10^3 = 481.06 W
            out = turbine_model(1, 4, 10, tc.cfg.phys);
            tc.verifyEqual(out.P_wind, 481.06, 'AbsTol', 0.01);
            tc.verifyEqual(out.P_elec, 481.06 * 0.35 * 0.80, 'AbsTol', 0.01);
        end

        function powerScalesWithWindSpeedCubed(tc)
            a = turbine_model(1, 4, 4, tc.cfg.phys);
            b = turbine_model(1, 4, 8, tc.cfg.phys);
            tc.verifyEqual(b.P_elec / a.P_elec, 8, 'RelTol', 1e-12);
        end

        function powerScalesWithDiameterSquared(tc)
            a = turbine_model(0.5, 4, 6, tc.cfg.phys);
            b = turbine_model(1.0, 4, 6, tc.cfg.phys);
            tc.verifyEqual(b.P_elec / a.P_elec, 4, 'RelTol', 1e-12);
        end

        function neverExceedsBetzLimit(tc)
            v   = linspace(0, 25, 500);
            out = turbine_model(1.2, 5, v, tc.cfg.phys);
            tc.verifyLessThanOrEqual(out.P_elec, tc.cfg.phys.betz * out.P_wind + eps);
        end

        function zeroPowerBelowCutIn(tc)
            out = turbine_model(1, 4, tc.cfg.phys.v_cutin - 0.1, tc.cfg.phys);
            tc.verifyEqual(out.P_elec, 0);
            tc.verifyEqual(out.current, 0);
        end

        function cutInWorksForScalarWindAndSeveralTurbines(tc)
            % Regression check: a scalar wind speed with several turbines
            out = turbine_model([0.5; 1.0], [4; 4], 2.0, tc.cfg.phys);
            tc.verifyEqual(out.P_elec, [0; 0]);
        end

        function powerEqualsVoltageTimesCurrent(tc)
            v   = [3 5 8 12];
            out = turbine_model(0.8, 4, v, tc.cfg.phys);
            tc.verifyEqual(out.voltage .* out.current, out.P_elec, 'RelTol', 1e-12);
        end

        function rejectsNonPositiveDiameter(tc)
            tc.verifyError(@() turbine_model(-1, 4, 5, tc.cfg.phys), 'MATLAB:validators:mustBePositive');
            tc.verifyError(@() turbine_model(0, 4, 5, tc.cfg.phys),  'MATLAB:validators:mustBePositive');
        end

        function rejectsMismatchedSizes(tc)
            tc.verifyError(@() turbine_model([0.5; 1], [3; 4; 5], 5, tc.cfg.phys), 'turbine_model:sizeMismatch');
            tc.verifyError(@() turbine_model([0.5; 1], [3; 4], ones(3, 5), tc.cfg.phys), 'turbine_model:sizeMismatch');
        end

        function scalarDiameterWithSeveralTsrHasConsistentSizes(tc)
            out = turbine_model(0.8, [3; 5], [4 6 8], tc.cfg.phys);
            tc.verifySize(out.P_elec, [2 3]);
            tc.verifySize(out.current, [2 3]);
            tc.verifyEqual(out.voltage .* out.current, out.P_elec, 'RelTol', 1e-12);
        end

        function rejectsNegativeWindSpeed(tc)
            tc.verifyError(@() turbine_model(1, 4, -2, tc.cfg.phys), 'MATLAB:validators:mustBeNonnegative');
        end

        function windProfileShapeAndNonNegative(tc)
            rng(1);
            v = wind_profile([3; 6; 9], tc.cfg.wind.t, tc.cfg.wind);
            tc.verifySize(v, [3 numel(tc.cfg.wind.t)]);
            tc.verifyGreaterThanOrEqual(v, 0);
        end

        function windProfileMeanIsCloseToTarget(tc)
            rng(2);
            t = 0:1:5999;                              % long run, many gust cycles
            v = wind_profile(8, t, tc.cfg.wind);
            tc.verifyEqual(mean(v), 8, 'RelTol', 0.02);
        end

        function windProfileIsReproducibleWithSeed(tc)
            rng(7); a = wind_profile([4; 5], tc.cfg.wind.t, tc.cfg.wind);
            rng(7); b = wind_profile([4; 5], tc.cfg.wind.t, tc.cfg.wind);
            tc.verifyEqual(a, b);
        end
    end
end
