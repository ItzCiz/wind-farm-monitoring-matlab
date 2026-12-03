function cfg = project_config()
%PROJECT_CONFIG  Single source of truth for every parameter, turbine and path.
%
%   cfg = project_config() returns a struct used by every script in this
%   project. Change a value here and every analysis picks it up.
%
%   Units are SI unless stated otherwise.
%   Requires MATLAB R2022a or newer.

    % ---------------------------------------------------------------------
    % Paths (relative to the repository, so scripts run from any folder)
    % ---------------------------------------------------------------------
    cfg.root          = fileparts(fileparts(mfilename('fullpath')));
    cfg.path.datasets = fullfile(cfg.root, 'datasets');
    cfg.path.images   = fullfile(cfg.root, 'images');
    cfg.path.results  = fullfile(cfg.root, 'results');

    % ---------------------------------------------------------------------
    % Reproducibility: same seed -> identical results on every run
    % ---------------------------------------------------------------------
    cfg.seed = 42;

    % ---------------------------------------------------------------------
    % Physics of a small horizontal-axis wind turbine
    % ---------------------------------------------------------------------
    cfg.phys.rho     = 1.225;   % air density [kg/m^3] (sea level, 15 C)
    cfg.phys.Cp      = 0.35;    % power coefficient [-]; theoretical max (Betz) is 0.593
    cfg.phys.eta_gen = 0.80;    % generator + power electronics efficiency [-]
    cfg.phys.ke      = 0.01;    % generator voltage constant [V per RPM]
    cfg.phys.v_cutin = 2.5;     % cut-in wind speed: no power below this [m/s]
    cfg.phys.betz    = 16/27;   % Betz limit (0.593), used for checks

    % ---------------------------------------------------------------------
    % Wind input: mean + slow gust shared by all turbines + random turbulence
    % ---------------------------------------------------------------------
    cfg.wind.t        = 0:1:60; % time vector [s]
    cfg.wind.dt       = cfg.wind.t(2) - cfg.wind.t(1);  % sample time [s], derived from t
    cfg.wind.gust_amp = 0.15;   % gust amplitude as a fraction of mean wind
    cfg.wind.gust_T   = 60;     % gust period [s]
    cfg.wind.TI       = 0.10;   % turbulence intensity (std / mean)
    cfg.wind.num_runs = 1000;   % repeats used to average grid fluctuation per scenario

    % ---------------------------------------------------------------------
    % Single-turbine dataset analysis
    % ---------------------------------------------------------------------
    cfg.dataset.file    = 'sample_motor_dataset.csv';
    cfg.dataset.I_rated = 0.8;  % rated current of the simulated generator [A]

    % ---------------------------------------------------------------------
    % Multi-turbine farm (multi_turbine_simulation.m)
    %   D = rotor diameter [m], TSR = tip-speed ratio [-], v = mean wind [m/s]
    % ---------------------------------------------------------------------
    cfg.farm = struct( ...
        'name',  {'Turbine 1 (small, low wind)', 'Turbine 2 (medium, medium wind)', ...
                  'Turbine 3 (large, high wind)', 'Turbine 4 (medium, variable wind)'}, ...
        'D',     {0.5, 0.7, 0.9, 0.6}, ...
        'TSR',   {3,   4,   5,   3.5}, ...
        'v',     {3,   4.5, 6,   5}, ...
        'color', {[0.00 0.45 0.74], [0.85 0.33 0.10], [0.47 0.67 0.19], [0.49 0.18 0.56]});

    % ---------------------------------------------------------------------
    % Scenario comparison (advanced_analysis_multiturbine.m)
    %   Each row of 'turbines' is [D, TSR, v] for one turbine.
    % ---------------------------------------------------------------------
    cfg.scenarios = struct( ...
        'name', {'Different sizes', 'Different winds', 'Matched turbines', 'Worst case'}, ...
        'turbines', { ...
            [0.4 3.5 5;   0.6 3.5 5;   0.8 3.5 5;   1.0 3.5 5], ...  % same wind, D varies
            [0.7 4   3;   0.7 4   4.5; 0.7 4   6;   0.7 4   7.5], ... % same D, wind varies
            [0.6 4   4.5; 0.6 4   4.5; 0.6 4   4.5; 0.6 4   4.5], ... % all identical
            [0.3 3   2;   0.5 3.5 4;   0.8 4.5 6.5; 1.2 5   8]});     % maximum mismatch
end
