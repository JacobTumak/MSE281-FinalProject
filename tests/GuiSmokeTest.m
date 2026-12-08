classdef GuiSmokeTest < matlab.unittest.TestCase
    %GUISMOKETEST  The GUI opens, runs every mode and closes without errors.
    %   Works whether the math functions are stubs or finished: stubs only
    %   produce "waiting on math/..." notes, never errors.

    properties
        fig
    end

    methods (TestClassSetup)
        function addPaths(~)
            root = fileparts(fileparts(mfilename('fullpath')));
            addpath(root, fullfile(root, 'framework'));
            setupPaths();
        end
    end

    methods (TestMethodSetup)
        function openApp(tc)
            tc.fig = OscarTwin('Visible', 'off');
            tc.addTeardown(@() close(tc.fig, 'force'));
        end
    end

    methods (Test)
        function runsEveryTargetAndInput(tc)
            h = getappdata(tc.fig, 'app').h;
            for target = 1:numel(get(h.target, 'String'))
                for input = 1:3
                    set(h.target, 'Value', target);
                    set(h.inputType, 'Value', input);
                    press(h.inputType);
                    press(h.run);
                    res = getappdata(tc.fig, 'app').res;
                    tc.verifyNotEmpty(res, sprintf('target %d, input %d gave no result', target, input));
                    tc.verifyFalse(any(strcmp(res.stages(:, 2), 'ERROR')), ...
                        sprintf('target %d, input %d: %s', target, input, ...
                        strjoin(res.stages(:, 3)', '; ')));
                end
            end
        end

        function engagedMotorDriveAndFriction(tc)
            h = getappdata(tc.fig, 'app').h;
            set([h.engaged h.motorDrive h.friction], 'Value', 1);
            press(h.engaged);
            set(h.inputType, 'Value', 2); press(h.inputType);
            press(h.run);
            res = getappdata(tc.fig, 'app').res;
            tc.verifyTrue(res.p.engaged && res.p.motorDrive && res.p.frictionOn);
            tc.verifyFalse(any(strcmp(res.stages(:, 2), 'ERROR')), strjoin(res.stages(:, 3)', '; '));
        end

        function everyFrfSubsystemAndPreset(tc)
            h = getappdata(tc.fig, 'app').h;
            for k = 1:numel(get(h.frfSel, 'String'))
                set(h.frfSel, 'Value', k); press(h.frfSel);
                set(h.selW, 'String', '50'); press(h.selW);
            end
            press(h.under); press(h.crit); press(h.over);
            press(h.reset);
        end

        function everyDemoScenePlays(tc)
            play = getappdata(tc.fig, 'playScene');
            S = demoScenes();
            for k = 1:numel(S)
                play(k);
                app = getappdata(tc.fig, 'app');
                tc.verifyNotEmpty(app.res, S(k).name);
                tc.verifyFalse(any(strcmp(app.res.stages(:, 2), 'ERROR')), ...
                    sprintf('%s: %s', S(k).name, strjoin(app.res.stages(:, 3)', '; ')));
                if ~isempty(S(k).then)
                    tc.verifyNotEmpty(app.prevRes, [S(k).name ': no previous run kept']);
                end
            end
        end

        function importsLabData(tc)
            root = fileparts(fileparts(mfilename('fullpath')));
            imp = getappdata(tc.fig, 'importFile');
            imp(fullfile(root, 'data', 'lab1_D1_peaks.csv'), 'free');
            app = getappdata(tc.fig, 'app');
            tc.verifyEqual(numel(app.lab.free.t), 7);
            tc.verifyEqual(app.lab.free.x(1), 0.040938, 'AbsTol', 1e-9);   % mm -> m
        end
    end
end

function press(hh)
cb = get(hh, 'Callback');
if ~isempty(cb), feval(cb, hh, []); end
end
