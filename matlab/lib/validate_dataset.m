function T = validate_dataset(T)
%VALIDATE_DATASET  Check a turbine dataset table and standardise its column names.
%
%   T = validate_dataset(T)
%   Accepts either naming convention:
%     Time_s, Voltage_V, Current_A, RPM, Power_W     (units in the name)
%     Time,   Voltage,   Current,   RPM, Power
%   and returns a table with the first convention. Raises a clear error if
%   a column is missing, or if values are missing, non-numeric or negative.

    arguments
        T table
    end

    standard  = {'Time_s', 'Voltage_V', 'Current_A', 'RPM', 'Power_W'};
    alternate = {'Time',   'Voltage',   'Current',   'RPM', 'Power'};
    names     = T.Properties.VariableNames;

    for k = 1:numel(standard)
        if ismember(standard{k}, names)
            continue
        elseif ismember(alternate{k}, names)
            T = renamevars(T, alternate{k}, standard{k});
        else
            error('validate_dataset:missingColumn', ...
                'Dataset is missing column "%s" (or "%s"). Found: %s', ...
                standard{k}, alternate{k}, strjoin(names, ', '));
        end
    end

    for k = 1:numel(standard)
        col = T.(standard{k});
        if ~isnumeric(col)
            error('validate_dataset:notNumeric', 'Column "%s" must be numeric.', standard{k});
        end
        if any(isnan(col))
            error('validate_dataset:missingValues', 'Column "%s" contains missing values.', standard{k});
        end
        if any(col < 0)
            error('validate_dataset:negativeValues', 'Column "%s" contains negative values.', standard{k});
        end
    end

    if height(T) < 2
        error('validate_dataset:tooShort', 'Dataset needs at least two rows.');
    end
end
