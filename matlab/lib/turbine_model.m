function out = turbine_model(D, TSR, v, phys)
%TURBINE_MODEL  Small wind turbine: wind speed -> aerodynamic and electrical outputs.
%
%   out = turbine_model(D, TSR, v, phys)
%     D    : rotor diameter [m]   (scalar or column vector, one per turbine)
%     TSR  : tip-speed ratio [-]  (scalar or column vector, one per turbine)
%     v    : wind speed [m/s]     (scalar, row vector, or [turbines x time] matrix)
%     phys : physics parameters (see project_config: rho, Cp, eta_gen, ke, v_cutin)
%
%   Equations
%     A      = pi * D^2 / 4                swept rotor area            [m^2]
%     P_wind = 0.5 * rho * A * v^3         power carried by the wind   [W]
%     P_elec = eta_gen * Cp * P_wind       electrical output           [W]
%              (0 when v < v_cutin)
%     RPM    = 60 * v * TSR / (pi * D)     from TSR = blade-tip speed / wind speed
%     V      = ke * RPM                    DC generator voltage        [V]
%     I      = P_elec / V                  output current              [A]
%
%   Because Cp < Betz limit (0.593), P_elec can never exceed P_wind.

    arguments
        D    (:,1) double {mustBePositive}
        TSR  (:,1) double {mustBePositive}
        v          double {mustBeNonnegative}
        phys struct
    end

    A = pi * D.^2 / 4;

    out.P_wind  = 0.5 * phys.rho .* A .* v.^3;
    % Multiplying by the logical mask (instead of indexing) keeps this correct
    % when v is a scalar but D is a vector of several turbines.
    out.P_elec  = phys.eta_gen * phys.Cp .* out.P_wind .* (v >= phys.v_cutin);

    out.rpm     = 60 .* v .* TSR ./ (pi .* D);
    out.voltage = phys.ke .* out.rpm;

    out.current = zeros(size(out.P_elec));
    spinning    = out.voltage > 0;
    out.current(spinning) = out.P_elec(spinning) ./ out.voltage(spinning);
end
