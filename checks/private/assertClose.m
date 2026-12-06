function assertClose(actual, expected, relTol, what, absTol)
%ASSERTCLOSE  Error with a readable message unless actual is close to expected.
%   Passes when |actual - expected| <= relTol*|expected| + absTol.
if nargin < 4, what = 'value'; end
if nargin < 5, absTol = 0; end
actual = actual(:); expected = expected(:);
if numel(actual) ~= numel(expected)
    error('OSCAR:checkFailed', '%s: expected %d value(s) but got %d.', ...
        what, numel(expected), numel(actual));
end
bad = find(~(abs(actual - expected) <= relTol*abs(expected) + absTol), 1);
if ~isempty(bad)
    error('OSCAR:checkFailed', '%s: expected %s but got %s.', ...
        what, fmt(expected(bad)), fmt(actual(bad)));
end
end

function s = fmt(v)
if isreal(v)
    s = sprintf('%.6g', v);
else
    s = sprintf('%.6g%+.6gj', real(v), imag(v));
end
end
