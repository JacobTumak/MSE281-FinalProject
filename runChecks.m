function results = runChecks(name)
%RUNCHECKS  Run the math checks and print a status table.
%
%   runChecks                      check every function in math/
%   runChecks cartDisengagedDeriv  check one function
%
%   Each line says PASS, TODO (still a stub) or FAIL (with the reason).
%   Works in MATLAB and GNU Octave. CI runs the same checks through tests/.

setupPathsLocal();
if nargin < 1
    files = dir(fullfile(fileparts(mfilename('fullpath')), 'checks', 'check_*.m'));
    names = sort(strrep({files.name}, '.m', ''));
else
    names = {['check_' regexprep(name, '^check_', '')]};
end

results = struct('name', {}, 'status', {}, 'message', {});
fprintf('\n  %-22s %-6s %s\n', 'FUNCTION', 'STATUS', 'DETAILS');
fprintf('  %s\n', repmat('-', 1, 70));
for k = 1:numel(names)
    fn = strrep(names{k}, 'check_', '');
    try
        feval(names{k});
        status = 'PASS'; msg = '';
    catch err
        if strcmp(err.identifier, 'OSCAR:notImplemented')
            status = 'TODO'; msg = 'not implemented yet';
            % A check can depend on another function (e.g. friction).
            stub = regexp(err.message, '^(\w+) is not implemented', 'tokens', 'once');
            if ~isempty(stub) && ~strcmp(stub{1}, fn)
                msg = sprintf('waiting on %s', stub{1});
            end
        else
            status = 'FAIL'; msg = err.message;
        end
    end
    results(end+1) = struct('name', fn, 'status', status, 'message', msg); %#ok<AGROW>
    fprintf('  %-22s %-6s %s\n', fn, status, msg);
end
n = @(s) sum(strcmp({results.status}, s));
fprintf('  %s\n  %d passed, %d to do, %d failed\n\n', repmat('-', 1, 70), ...
    n('PASS'), n('TODO'), n('FAIL'));
if nargout == 0, clear results; end
end

function setupPathsLocal()
root = fileparts(mfilename('fullpath'));
addpath(fullfile(root, 'framework'));
setupPaths();
end
