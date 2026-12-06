function assertFields(s, names, fname)
%ASSERTFIELDS  Error unless struct s has every field in names.
assertTrue(isstruct(s), sprintf('%s must return a struct.', fname));
for k = 1:numel(names)
    assertTrue(isfield(s, names{k}), ...
        sprintf('%s output is missing the field ".%s".', fname, names{k}));
end
end
