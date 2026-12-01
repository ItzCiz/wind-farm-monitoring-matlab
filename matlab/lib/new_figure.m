function fig = new_figure(name, size_px)
%NEW_FIGURE  Create a white-background figure that looks the same on every MATLAB release.
%
%   fig = new_figure(name, [width height])
%   MATLAB R2025a+ can default to a dark theme; this forces the light theme
%   so saved PNGs are readable in reports and on GitHub (light or dark mode).

    arguments
        name    (1,:) char
        size_px (1,2) double = [900 600]
    end

    fig = figure('Name', name, 'Color', 'w', 'Position', [100 100 size_px]);
    if ~isMATLABReleaseOlderThan("R2025a")
        theme(fig, 'light');
    end
end
