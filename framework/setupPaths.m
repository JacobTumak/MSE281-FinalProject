function root = setupPaths()
%SETUPPATHS  Add the project folders to the MATLAB path. Safe to call repeatedly.
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'math'), fullfile(root, 'framework'), ...
        fullfile(root, 'checks'), root);
end
