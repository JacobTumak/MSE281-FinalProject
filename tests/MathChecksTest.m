classdef MathChecksTest < matlab.unittest.TestCase
    %MATHCHECKSTEST  Runs every checks/check_*.m as a separate test (used by CI).
    %
    %   A check whose math function is still a stub is reported as
    %   INCOMPLETE (assumption failed), not FAILED, so pull requests stay
    %   green while the team works through the stubs. A wrong answer FAILS.
    %
    %   Locally, runChecks gives the same information in a friendlier table.

    properties (TestParameter)
        checkName = listChecks();
    end

    methods (TestClassSetup)
        function addPaths(~)
            root = fileparts(fileparts(mfilename('fullpath')));
            addpath(fullfile(root, 'framework'));
            setupPaths();
        end
    end

    methods (Test)
        function runCheck(tc, checkName)
            try
                feval(checkName);
            catch err
                if strcmp(err.identifier, 'OSCAR:notImplemented')
                    tc.assumeFail(err.message);
                else
                    tc.verifyFail(sprintf('%s failed: %s', checkName, err.message));
                end
            end
        end
    end
end

function names = listChecks()
root = fileparts(fileparts(mfilename('fullpath')));
files = dir(fullfile(root, 'checks', 'check_*.m'));
names = sort(strrep({files.name}, '.m', ''));
end
