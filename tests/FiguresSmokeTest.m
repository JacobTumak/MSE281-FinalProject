classdef FiguresSmokeTest < matlab.unittest.TestCase
    %FIGURESSMOKETEST  analysis/makeFigures runs and writes all eight report figures.
    %   Writes to a temporary folder, so the committed figures/ are untouched.

    methods (Test)
        function writesAllFigures(tc)
            root = fileparts(fileparts(mfilename('fullpath')));
            addpath(fullfile(root, 'analysis'));
            out = tempname; mkdir(out);
            tc.addTeardown(@() rmdir(out, 's'));
            makeFigures(out);
            files = dir(fullfile(out, 'fig*.png'));
            tc.verifyEqual(numel(files), 8, 'expected 8 figure files');
        end
    end
end
