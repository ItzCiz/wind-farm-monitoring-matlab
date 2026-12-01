function v = wind_profile(v_mean, t, wind)
%WIND_PROFILE  Wind speed time series for one or more turbines.
%
%   v = wind_profile(v_mean, t, wind)
%     v_mean : mean wind speed of each turbine [m/s] (vector, one per turbine)
%     t      : time vector [s]
%     wind   : struct with fields gust_amp, gust_T, TI (see project_config)
%     v      : wind speed [m/s], matrix of size [numel(v_mean) x numel(t)]
%
%   Model:  v(t) = v_mean * (1 + gust(t) + turbulence(t))
%     gust       = slow sinusoid shared by all turbines (same weather front)
%     turbulence = independent Gaussian noise per turbine, std = TI
%   Speeds are floored at zero. Call rng(seed) first for repeatable output.

    arguments
        v_mean (:,1) double {mustBeNonnegative}
        t      (1,:) double
        wind   struct
    end

    gust = wind.gust_amp * sin(2*pi*t / wind.gust_T);       % 1 x N, shared
    turb = wind.TI * randn(numel(v_mean), numel(t));         % M x N, independent
    v    = max(v_mean .* (1 + gust + turb), 0);
end
