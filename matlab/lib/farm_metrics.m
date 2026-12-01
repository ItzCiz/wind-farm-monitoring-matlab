function m = farm_metrics(P_elec, P_wind, voltage, dt)
%FARM_METRICS  Performance metrics for turbines feeding one shared DC bus.
%
%   m = farm_metrics(P_elec, P_wind, voltage, dt)
%     P_elec  : electrical power  [W], matrix [turbines x time]
%     P_wind  : wind power        [W], matrix [turbines x time]
%     voltage : generator voltage [V], matrix [turbines x time]
%     dt      : sample time [s]
%
%   Each metric answers one question (maps to the project's research problems):
%     imbalance_pct    - Problem 1: how unequal are the turbines' average outputs?
%                        Coefficient of variation of turbine mean power (std/mean).
%     voltage_spread_V - Problem 2: how far apart are the turbines' bus voltages?
%                        Highest minus lowest mean turbine voltage.
%     grid_cv_pct      - Grid stability: how much does total power fluctuate in time?
%                        Coefficient of variation of total power over time.
%     max_ramp_Wps     - Grid stability: largest step change in total power [W/s].
%     efficiency_pct   - Problem 3: electrical energy out / wind energy available.
%     grid_mean_W      - Mean total power delivered to the bus [W].
%     energy_J         - Energy delivered over the run (trapezoidal integration) [J].
%
%   Requires MATLAB R2022a or newer.

    arguments
        P_elec  double
        P_wind  double
        voltage double
        dt (1,1) double {mustBePositive}
    end

    turbine_mean = mean(P_elec, 2);
    total        = sum(P_elec, 1);

    m.turbine_mean_W   = turbine_mean;
    m.imbalance_pct    = 100 * safe_ratio(std(turbine_mean), mean(turbine_mean));
    m.voltage_spread_V = max(mean(voltage, 2)) - min(mean(voltage, 2));
    m.grid_mean_W      = mean(total);
    m.grid_cv_pct      = 100 * safe_ratio(std(total), mean(total));
    if numel(total) < 2
        m.max_ramp_Wps = NaN;                  % a ramp needs at least two samples
    else
        m.max_ramp_Wps = max(abs(diff(total))) / dt;
    end
    m.efficiency_pct   = 100 * safe_ratio(sum(P_elec, 'all'), sum(P_wind, 'all'));
    m.energy_J         = trapz(total) * dt;
end

function r = safe_ratio(a, b)
% Avoid divide-by-zero when nothing is generated (e.g. all turbines below cut-in).
    if b == 0
        r = NaN;
    else
        r = a / b;
    end
end
