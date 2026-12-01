function style_axes(ax, x_label, y_label, title_text)
%STYLE_AXES  Apply the project's standard axis styling in one call.
%
%   style_axes(ax, x_label, y_label, title_text)
%   Replaces the five-line set(gca, ...) block that used to be repeated
%   in every subplot.

    arguments
        ax         (1,1) matlab.graphics.axis.Axes
        x_label    (1,:) char = ''
        y_label    (1,:) char = ''
        title_text (1,:) char = ''
    end

    grid(ax, 'on');
    box(ax, 'on');
    ax.FontSize  = 11;
    ax.GridAlpha = 0.25;
    if ~isempty(x_label),    xlabel(ax, x_label, 'FontWeight', 'bold'); end
    if ~isempty(y_label),    ylabel(ax, y_label, 'FontWeight', 'bold'); end
    if ~isempty(title_text), title(ax, title_text, 'FontWeight', 'bold'); end
end
