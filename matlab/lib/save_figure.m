function save_figure(fig, folder, file_name)
%SAVE_FIGURE  Save a figure as a 150-dpi PNG, creating the folder if needed.
%
%   save_figure(fig, folder, file_name)

    arguments
        fig       (1,1) matlab.ui.Figure
        folder    (1,:) char
        file_name (1,:) char
    end

    if ~isfolder(folder)
        mkdir(folder);
    end
    out_file = fullfile(folder, file_name);
    exportgraphics(fig, out_file, 'Resolution', 150, 'BackgroundColor', 'white');
    fprintf('Saved figure: %s\n', out_file);
end
