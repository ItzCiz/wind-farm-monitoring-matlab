%% Stream Multi-Turbine Simulation Results to a ThingSpeak Dashboard
% Author:  Muhammad Cezanne Niyaz
% Created: May 2026 (final-year project) - revised December 2026 (portfolio audit)
%
% Purpose
%   Sends the output of multi_turbine_simulation.m to a ThingSpeak channel,
%   one time step per write, so the online dashboard shows the simulation.
%
% Before running
%   1. Run multi_turbine_simulation.m (creates results/multi_turbine_results.csv).
%   2. Set your channel details as environment variables - never in code:
%        setenv('THINGSPEAK_WRITE_KEY',  '<your channel write API key>')
%        setenv('THINGSPEAK_CHANNEL_ID', '<your channel number>')
%
% Channel fields
%   1-4  Turbine 1-4 electrical power [W]
%   5    Total grid power [W]
%   6    Grid fluctuation [%] - CV of total power over the last 10 samples
%
% Requires MATLAB R2022a+ with ThingSpeak support (MATLAB Online includes it).
% The free ThingSpeak tier accepts one write per 15 s; this script waits 20 s.

clear; clc;
addpath(fullfile(fileparts(mfilename('fullpath')), 'lib'));
cfg = setup_paths();

%% 1. Credentials from the environment
write_key  = getenv('THINGSPEAK_WRITE_KEY');
channel_id = str2double(getenv('THINGSPEAK_CHANNEL_ID'));
if isempty(write_key) || isnan(channel_id)
    error('thingspeak_upload:noCredentials', ...
        'Set THINGSPEAK_WRITE_KEY and THINGSPEAK_CHANNEL_ID with setenv before running.');
end

%% 2. Load simulation results
results_file = fullfile(cfg.path.results, 'multi_turbine_results.csv');
if ~isfile(results_file)
    error('thingspeak_upload:noResults', ...
        'Results not found (%s). Run multi_turbine_simulation first.', results_file);
end
results = readtable(results_file);
turbine_cols = results.Properties.VariableNames( ...
    ~cellfun(@isempty, regexp(results.Properties.VariableNames, '^Turbine\d+_W$')));
P     = results{:, turbine_cols};
total = results.Total_Power_W;
if size(P, 2) ~= 4
    error('thingspeak_upload:fieldCount', 'Expected 4 turbine columns, found %d.', size(P, 2));
end

%% 3. Upload settings
window      = 10;                          % samples in the rolling fluctuation window
max_rows    = min(height(results), 100);   % keep runs short (~35 min for 100 rows)
interval_s  = 20;                          % seconds between writes (free tier minimum is 15)
max_retries = 2;

fprintf('Uploading %d rows to ThingSpeak channel %d (about %.0f minutes)...\n', ...
    max_rows, channel_id, max_rows * interval_s / 60);

%% 4. Upload loop
for k = 1:max_rows
    recent  = total(max(1, k - window + 1):k);
    grid_cv = 100 * std(recent) / mean(recent);
    values  = {P(k, 1), P(k, 2), P(k, 3), P(k, 4), total(k), grid_cv};

    for attempt = 1:(max_retries + 1)
        try
            thingSpeakWrite(channel_id, 'Fields', 1:6, 'Values', values, 'WriteKey', write_key);
            fprintf('Row %3d/%d sent: total = %6.2f W, grid CV = %5.1f %%\n', ...
                k, max_rows, total(k), grid_cv);
            break
        catch err
            if attempt > max_retries
                error('thingspeak_upload:writeFailed', 'Row %d failed after %d attempts: %s', ...
                    k, attempt, err.message);
            end
            warning('Row %d attempt %d failed (%s). Retrying in %d s.', ...
                k, attempt, err.message, interval_s);
            pause(interval_s);
        end
    end

    if k < max_rows
        pause(interval_s);
    end
end

fprintf('Upload complete.\n');
