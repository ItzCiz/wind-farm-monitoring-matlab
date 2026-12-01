function run_all()
%RUN_ALL  Run every analysis in order and regenerate all figures and results.
%
%   run_all()   from any folder (with this file on the path), or
%   run('matlab/run_all.m') from the repository root.
%
%   1. wind_turbine_analysis           single-turbine dataset analysis
%   2. multi_turbine_simulation        four-turbine farm on one DC bus
%   3. advanced_analysis_multiturbine  four-scenario comparison
%
%   thingspeak_upload is NOT run here: it needs credentials and takes ~20 min.

    here    = fileparts(mfilename('fullpath'));
    scripts = {'wind_turbine_analysis', 'multi_turbine_simulation', 'advanced_analysis_multiturbine'};

    for k = 1:numel(scripts)
        fprintf('\n################ %d/%d: %s ################\n', k, numel(scripts), scripts{k});
        run_isolated(fullfile(here, [scripts{k} '.m']));
    end

    close all;
    cfg = project_config();
    fprintf('\nAll analyses complete.\n  Figures: %s\n  Results: %s\n', cfg.path.images, cfg.path.results);
end

function run_isolated(script_file)
% Each script starts with "clear", so run it inside its own function
% workspace - otherwise it would wipe run_all's loop variables.
    run(script_file);
end
