function cfg = setup_paths()
%SETUP_PATHS  Put the project's MATLAB folders on the path and return the config.
%
%   cfg = setup_paths() is called at the top of every script so that the
%   scripts work no matter which folder MATLAB is currently in.

    lib_dir    = fileparts(mfilename('fullpath'));
    matlab_dir = fileparts(lib_dir);
    addpath(matlab_dir, lib_dir);

    cfg = project_config();
    if ~isfolder(cfg.path.results), mkdir(cfg.path.results); end
    if ~isfolder(cfg.path.images),  mkdir(cfg.path.images);  end
end
