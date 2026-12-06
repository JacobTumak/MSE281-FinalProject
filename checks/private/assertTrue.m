function assertTrue(cond, msg)
%ASSERTTRUE  Error with a readable message unless cond is true.
if ~(islogical(cond) || isnumeric(cond)) || isempty(cond) || ~all(cond(:))
    error('OSCAR:checkFailed', '%s', msg);
end
end
