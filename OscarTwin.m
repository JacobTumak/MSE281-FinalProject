function fig = OscarTwin(varargin)
%OSCARTWIN  OSCAR digital twin: MSE 281 final project GUI.
%
%   OscarTwin                       open the app
%   fig = OscarTwin('Visible','off') open it hidden (used by the tests)
%
%   The GUI contains no physics. Every equation is a function in math/,
%   and panels whose math is still a stub say "waiting on math/<name>.m".
%   Run runChecks to see which math functions are done.
%
%   Layout follows Appendix A of the project outline: animation and inputs
%   on top, time responses, then FRF / s-plane, then the selected-frequency
%   readout and the model comparison table.

root = fileparts(mfilename('fullpath'));
addpath(fullfile(root, 'framework'));
setupPaths();

app = struct();
app.p = defaultParams();
app.spec = paramSpec();
app.res = [];
app.prevRes = [];          % last run, drawn in grey when 'Keep previous run' is on
app.lab = struct('free', [], 'step', [], 'sweep', []);
app.selW = [];
app.frf = [];
app.targets = {'twin', 'cart', 'motor', 'accel', 'rc'};
app.frfKeys = {'cartForce', 'cartMotor', 'motor', 'accel', 'rc'};
app.inputTypes = {'free', 'step', 'sine'};

fig = figure('Name', 'OSCAR Digital Twin - MSE 281', 'NumberTitle', 'off', ...
    'MenuBar', 'none', 'ToolBar', 'none', 'Color', [0.94 0.95 0.97], ...
    'Units', 'pixels', 'Position', [20 20 1560 900], varargin{:});
% Always draw the app in MATLAB's light theme. In dark mode MATLAB recolours
% text and axes, but our panels set light backgrounds, so labels came out as
% faint grey on white and the plots turned black. theme() and the dark figure
% theme both arrived in R2025a, so on older MATLAB the call fails, the catch
% skips it, and figures are already light there. The Color set above is kept.
try, theme(fig, 'light'); catch, end
app.h = buildLayout(fig, app);
setappdata(fig, 'app', app);
setappdata(fig, 'playing', false);
% Hooks for tests and scripts: import a file without dialogs, run once.
setappdata(fig, 'importFile', @(file, role) doImport(fig, file, role));
setappdata(fig, 'runOnce', @() onRun(fig));

updateInputControls(fig);
refreshParamTable(fig);
refreshFRF(fig);
refreshComparison(fig);
fitColumns(fig);
try
    set(fig, 'SizeChangedFcn', @(s, e) fitColumns(fig));
catch
    set(fig, 'ResizeFcn', @(s, e) fitColumns(fig));       % older Octave
end
setappdata(fig, 'playScene', @(k) applyScene(fig, k));    % for scripts and tests
if nargout == 0, clear fig; end
end

% =========================================================================
%  Layout
% =========================================================================
function h = buildLayout(fig, app)
P = @(title, pos) uipanel('Parent', fig, 'Title', title, 'Units', 'normalized', ...
    'Position', pos, 'FontWeight', 'bold', 'BackgroundColor', [0.98 0.98 0.99]);
bg = [0.98 0.98 0.99];

% ---------- Inputs and simulation (top left) ----------------------------
pIn = P('Inputs and simulation', [0.005 0.585 0.25 0.41]);
rows = 15; rh = 1/rows;
row = @(k) 1 - k*rh;                     % bottom of row k (k = 1 is the top row)
% (Callbacks are made here, not inside the helper lambdas below: Octave cannot
%  resolve local functions from a lambda created inside another lambda.)
inputCb  = @(s, e) onInputChanged(fig);
toggleCb = @(s, e) onToggle(fig);
lab = @(k, s) uicontrol(pIn, 'Style', 'text', 'String', s, 'Units', 'normalized', ...
    'Position', [0.02 row(k) 0.33 rh*0.85], 'HorizontalAlignment', 'left', 'BackgroundColor', bg);
ed  = @(k, v) uicontrol(pIn, 'Style', 'edit', 'String', v, 'Units', 'normalized', ...
    'Position', [0.36 row(k) 0.25 rh*0.9], 'BackgroundColor', 'w', ...
    'Callback', inputCb);
un  = @(k, s) uicontrol(pIn, 'Style', 'text', 'String', s, 'Units', 'normalized', ...
    'Position', [0.63 row(k) 0.36 rh*0.85], 'HorizontalAlignment', 'left', 'BackgroundColor', bg);

lab(1, 'Simulate:');
h.target = uicontrol(pIn, 'Style', 'popupmenu', 'Units', 'normalized', ...
    'Position', [0.36 row(1) 0.62 rh*0.9], 'BackgroundColor', 'w', 'String', ...
    {'Full twin (cart > sensor > filter)', 'Cart only', 'DC motor only', ...
     'Accelerometer only', 'RC filter only'}, 'Callback', @(s, e) onInputChanged(fig));
lab(2, 'Input type:');
h.inputType = uicontrol(pIn, 'Style', 'popupmenu', 'Units', 'normalized', ...
    'Position', [0.36 row(2) 0.62 rh*0.9], 'BackgroundColor', 'w', ...
    'String', {'Free response', 'Step', 'Sine'}, 'Callback', @(s, e) onInputChanged(fig));
lab(3, 'Amplitude:');    h.amp   = ed(3, '5');     h.ampUnits = un(3, 'N');
lab(4, 'Frequency:');    h.freq  = ed(4, '2');     un(4, 'Hz');
lab(5, 'Step time:');    h.tStep = ed(5, '0.2');   un(5, 's');
lab(6, 'Initial x0:');   h.x0    = ed(6, '40.9');  un(6, 'mm');
lab(7, 'Initial v0:');   h.v0    = ed(7, '0');     un(7, 'mm/s');
lab(8, 'Duration:');     h.tEnd  = ed(8, '3');     un(8, 's');

cb = @(k, s, tip) uicontrol(pIn, 'Style', 'checkbox', 'String', s, 'Units', 'normalized', ...
    'Position', [0.02 row(k) 0.96 rh*0.9], 'BackgroundColor', bg, 'TooltipString', tip, ...
    'Callback', toggleCb);
h.engaged = cb(9,  'Motor/cable engaged (adds k_c, input becomes y_m)', ...
    'Checkpoint 2: m x'''' + c x'' + (k0 + kc) x = kc ym');
h.motorDrive = cb(10, 'Drive y_m from DC motor model (idealized, no load feedback)', ...
    'y_m = r * theta from motorDeriv; the motor does not feel the cable force');
h.friction = cb(11, 'Friction ON (uses cf and Fc from the table)', ...
    'Checkpoint 4: Ff = frictionForce(v, p)');

btn = @(x, w, k, s, fn, col) uicontrol(pIn, 'Style', 'pushbutton', 'String', s, ...
    'Units', 'normalized', 'Position', [x row(k) w rh*1.1], 'Callback', fn, ...
    'BackgroundColor', col, 'FontWeight', 'bold');
h.run   = btn(0.02, 0.31, 12.6, 'Run simulation', @(s, e) onRun(fig), [0.55 0.85 0.55]);
h.play  = btn(0.35, 0.31, 12.6, 'Play animation', @(s, e) onPlay(fig), [0.85 0.9 1]);
h.reset = btn(0.68, 0.30, 12.6, 'Reset', @(s, e) onReset(fig), [0.92 0.92 0.92]);
uicontrol(pIn, 'Style', 'text', 'String', 'Set c0 for:', 'Units', 'normalized', ...
    'Position', [0.02 row(14.3) 0.22 rh*0.85], 'HorizontalAlignment', 'left', 'BackgroundColor', bg);
h.under = btn(0.25, 0.24, 14.3, 'Under (0.2)', @(s, e) onPreset(fig, 0.2), [0.95 0.95 0.95]);
h.crit  = btn(0.50, 0.24, 14.3, 'Critical (1)', @(s, e) onPreset(fig, 1), [0.95 0.95 0.95]);
h.over  = btn(0.75, 0.23, 14.3, 'Over (2)',     @(s, e) onPreset(fig, 2), [0.95 0.95 0.95]);
set([h.under h.crit h.over], 'FontWeight', 'normal');

% ---------- Parameters ----------------------------------------------------
pPar = P('Subsystems and parameters (edit Value)', [0.005 0.265 0.25 0.315]);
h.params = uitable('Parent', pPar, 'Units', 'normalized', 'Position', [0.01 0.01 0.98 0.98], ...
    'ColumnName', {'Parameter', 'Value', 'Units', 'Source'}, ...
    'ColumnEditable', [false true false false], 'RowName', [], ...
    'CellEditCallback', @(s, e) onParamEdit(fig, e));

% ---------- Lab data -------------------------------------------------------
pLab = P('Lab data (import / export)', [0.005 0.15 0.25 0.11]);
uicontrol(pLab, 'Style', 'pushbutton', 'String', 'Import lab CSV...', 'Units', 'normalized', ...
    'Position', [0.02 0.58 0.31 0.38], 'Callback', @(s, e) onImport(fig));
uicontrol(pLab, 'Style', 'pushbutton', 'String', 'Export results...', 'Units', 'normalized', ...
    'Position', [0.35 0.58 0.31 0.38], 'Callback', @(s, e) onExport(fig));
h.overlay = uicontrol(pLab, 'Style', 'checkbox', 'String', 'Overlay', 'Value', 1, ...
    'Units', 'normalized', 'Position', [0.69 0.58 0.3 0.38], 'BackgroundColor', bg, ...
    'Callback', @(s, e) refreshPlots(fig));
h.labList = uicontrol(pLab, 'Style', 'text', 'String', 'No lab data loaded.', ...
    'Units', 'normalized', 'Position', [0.02 0.02 0.96 0.52], ...
    'HorizontalAlignment', 'left', 'BackgroundColor', bg, 'FontSize', 8);

% ---------- Demo scenes and math status ----------------------------------------
pDemo = P('Demo scenes (for filming) and math status', [0.005 0.005 0.25 0.14]);
scenes = demoScenes();
h.sceneSel = uicontrol(pDemo, 'Style', 'popupmenu', 'String', {scenes.name}, 'Units', 'normalized', ...
    'Position', [0.02 0.72 0.62 0.25], 'BackgroundColor', 'w');
uicontrol(pDemo, 'Style', 'pushbutton', 'String', 'Play scene', 'Units', 'normalized', ...
    'Position', [0.66 0.70 0.32 0.28], 'FontWeight', 'bold', 'BackgroundColor', [1 0.85 0.55], ...
    'Callback', @(s, e) onPlayScene(fig));
h.keepPrev = uicontrol(pDemo, 'Style', 'checkbox', 'String', 'Keep previous run (grey)', ...
    'Units', 'normalized', 'Position', [0.02 0.42 0.62 0.25], 'BackgroundColor', bg, ...
    'TooltipString', 'Draw the last run in grey so a parameter change can be compared');
uicontrol(pDemo, 'Style', 'pushbutton', 'String', 'Check math', 'Units', 'normalized', ...
    'Position', [0.66 0.40 0.32 0.28], 'Callback', @(s, e) onCheckMath(fig));
h.mathStatus = uicontrol(pDemo, 'Style', 'text', 'String', 'Pick a scene and press "Play scene".', ...
    'Units', 'normalized', 'Position', [0.02 0.01 0.96 0.38], 'HorizontalAlignment', 'left', ...
    'BackgroundColor', bg, 'FontSize', 8, 'ForegroundColor', [0.15 0.15 0.45]);

% ---------- Animation and digital displays ---------------------------------
pAn = P('OSCAR system (animation)', [0.26 0.75 0.47 0.245]);
h.animAx = axes('Parent', pAn, 'Position', [0.01 0.02 0.98 0.96]);
h.scene = oscarScene('create', h.animAx);

pDisp = P('Digital displays', [0.735 0.75 0.26 0.245]);
h.readout = uicontrol(pDisp, 'Style', 'text', 'Units', 'normalized', ...
    'Position', [0.03 0.36 0.94 0.62], 'HorizontalAlignment', 'left', ...
    'FontName', 'FixedWidth', 'FontSize', 10, 'BackgroundColor', bg, 'String', '');
h.stages = uicontrol(pDisp, 'Style', 'text', 'Units', 'normalized', ...
    'Position', [0.03 0.02 0.94 0.33], 'HorizontalAlignment', 'left', ...
    'FontSize', 8, 'BackgroundColor', bg, 'ForegroundColor', [0.3 0.3 0.3], ...
    'String', 'Press "Run simulation".');

% ---------- Time plots --------------------------------------------------------
pT = P('Time response', [0.26 0.455 0.365 0.29]);
h.axTime = axes('Parent', pT, 'Position', [0.12 0.17 0.85 0.75]);
pA = P('Acceleration signals', [0.63 0.455 0.365 0.29]);
h.axAcc = axes('Parent', pA, 'Position', [0.12 0.17 0.85 0.75]);

% ---------- Frequency response ----------------------------------------------
pF = P('Frequency response and s-plane (click a point on |H| or phase)', [0.26 0.215 0.735 0.235]);
uicontrol(pF, 'Style', 'text', 'String', 'Subsystem:', 'Units', 'normalized', ...
    'Position', [0.01 0.89 0.07 0.09], 'HorizontalAlignment', 'left', 'BackgroundColor', bg);
h.frfSel = uicontrol(pF, 'Style', 'popupmenu', 'Units', 'normalized', ...
    'Position', [0.08 0.89 0.3 0.1], 'BackgroundColor', 'w', 'String', ...
    {'Cart, disengaged: X/F (force input)', 'Cart, engaged: X/Y_m (motor-side input)', ...
     'DC motor: Y_m/U', 'Accelerometer: a_hat/x''''', 'RC filter: V_f/V_in'}, ...
    'Callback', @(s, e) refreshFRF(fig));
h.normMag = uicontrol(pF, 'Style', 'checkbox', 'String', 'Normalize |H| by DC gain', ...
    'Units', 'normalized', 'Position', [0.40 0.89 0.2 0.1], 'BackgroundColor', bg, ...
    'Callback', @(s, e) refreshFRF(fig));
h.axMag   = axes('Parent', pF, 'Position', [0.05 0.16 0.27 0.60]);
h.axPhase = axes('Parent', pF, 'Position', [0.385 0.16 0.27 0.60]);
h.axPoles = axes('Parent', pF, 'Position', [0.72 0.16 0.26 0.60]);

% ---------- Selected-frequency readout ----------------------------------------
pR = P('Identification at selected frequency', [0.26 0.005 0.36 0.205]);
uicontrol(pR, 'Style', 'text', 'String', 'w [rad/s]:', 'Units', 'normalized', ...
    'Position', [0.01 0.80 0.12 0.16], 'HorizontalAlignment', 'left', 'BackgroundColor', bg);
h.selW = uicontrol(pR, 'Style', 'edit', 'String', '', 'Units', 'normalized', ...
    'Position', [0.13 0.79 0.15 0.19], 'BackgroundColor', 'w', ...
    'Callback', @(s, e) onSelWEdit(fig));
h.frfReadout = uicontrol(pR, 'Style', 'text', 'Units', 'normalized', ...
    'Position', [0.01 0.30 0.98 0.47], 'HorizontalAlignment', 'left', ...
    'FontName', 'FixedWidth', 'FontSize', 9, 'BackgroundColor', bg, 'String', '');
h.orderNote = uicontrol(pR, 'Style', 'text', 'Units', 'normalized', ...
    'Position', [0.01 0.01 0.98 0.28], 'HorizontalAlignment', 'left', ...
    'FontSize', 8, 'BackgroundColor', bg, 'ForegroundColor', [0.2 0.2 0.2], 'String', '');

% ---------- Model comparison ---------------------------------------------------
pC = P('Model comparison (wn and zeta)', [0.625 0.005 0.37 0.205]);
h.compare = uitable('Parent', pC, 'Units', 'normalized', 'Position', [0.005 0.02 0.99 0.96], ...
    'ColumnName', {'Configuration / method', 'wn [rad/s]', 'zeta', 'Evidence / limitations'}, ...
    'RowName', [], 'ColumnEditable', false(1, 4), 'FontSize', 8);
end

% =========================================================================
%  Reading the controls
% =========================================================================
function [in, target] = readInputs(fig)
app = getappdata(fig, 'app'); h = app.h;
target = app.targets{get(h.target, 'Value')};
in.type   = app.inputTypes{get(h.inputType, 'Value')};
[~, scale] = ampUnits(app.p, target);
in.amp    = num(h.amp) * scale;
in.freqHz = num(h.freq);
in.tStep  = num(h.tStep);
in.x0     = num(h.x0) / 1000;
in.v0     = num(h.v0) / 1000;
in.tEnd   = max(0.1, num(h.tEnd));
if ~any(strcmp(target, {'twin', 'cart'}))
    in.x0 = 0; in.v0 = 0;
end
end

function v = num(hEdit)
v = str2double(get(hEdit, 'String'));
if isnan(v), v = 0; end
end

function [u, scale] = ampUnits(p, target)
%AMPUNITS  What the amplitude box means for the current configuration.
switch target
    case 'motor', u = 'command u (-)'; scale = 1;
    case 'accel', u = 'm/s^2 (true accel.)'; scale = 1;
    case 'rc',    u = 'V (filter input)'; scale = 1;
    otherwise
        if p.engaged && p.motorDrive
            u = 'command u (-)'; scale = 1;
        elseif p.engaged
            u = 'mm (y_m)'; scale = 1e-3;
        else
            u = 'N (force F)'; scale = 1;
        end
end
end

% =========================================================================
%  Callbacks
% =========================================================================
function onInputChanged(fig)
updateInputControls(fig);
end

function updateInputControls(fig)
app = getappdata(fig, 'app'); h = app.h;
target = app.targets{get(h.target, 'Value')};
type = app.inputTypes{get(h.inputType, 'Value')};
set(h.ampUnits, 'String', ampUnits(app.p, target));
onOff = {'off', 'on'};
set(h.amp,   'Enable', onOff{1 + ~strcmp(type, 'free')});
set(h.freq,  'Enable', onOff{1 + strcmp(type, 'sine')});
set(h.tStep, 'Enable', onOff{1 + strcmp(type, 'step')});
cartish = any(strcmp(target, {'twin', 'cart'}));
set([h.x0 h.v0], 'Enable', onOff{1 + cartish});
set(h.motorDrive, 'Enable', onOff{1 + (cartish && app.p.engaged)});
end

function onToggle(fig)
app = getappdata(fig, 'app'); h = app.h;
app.p.engaged    = logical(get(h.engaged, 'Value'));
app.p.motorDrive = logical(get(h.motorDrive, 'Value'));
app.p.frictionOn = logical(get(h.friction, 'Value'));
setappdata(fig, 'app', app);
updateInputControls(fig);
oscarScene('update', h.scene, 0, 0, app.p.engaged);
% Keep the FRF selector on the cart model that matches the configuration.
if get(h.frfSel, 'Value') <= 2
    set(h.frfSel, 'Value', 1 + app.p.engaged);
end
refreshFRF(fig);
refreshComparison(fig);
end

function onParamEdit(fig, e)
app = getappdata(fig, 'app');
r = e.Indices(1);
field = app.spec{r, 1}; scale = app.spec{r, 4};
v = e.NewData;
if ischar(v), v = str2double(v); end
if ~isscalar(v) || isnan(v) || v < 0
    warndlg(sprintf('%s must be a non-negative number.', app.spec{r, 2}), 'Invalid value');
else
    app.p.(field) = v / scale;
    setappdata(fig, 'app', app);
end
refreshParamTable(fig);
refreshFRF(fig);
refreshComparison(fig);
end

function onPreset(fig, zeta)
% Choose c0 so the CURRENT configuration has the requested damping ratio:
% zeta = c / (2 sqrt(m k))  ->  c0 = 2 zeta sqrt(m k)  (k = k0, or k0 + kc if engaged)
app = getappdata(fig, 'app');
k = app.p.k0 + app.p.engaged * app.p.kc;
app.p.c0 = 2 * zeta * sqrt(app.p.m * k);
setappdata(fig, 'app', app);
refreshParamTable(fig);
refreshFRF(fig);
onRun(fig);
end

function onReset(fig)
app = getappdata(fig, 'app'); h = app.h;
setappdata(fig, 'playing', false);
app.p = defaultParams();
app.res = [];
app.prevRes = [];
app.selW = [];
setappdata(fig, 'app', app);
set(h.keepPrev, 'Value', 0);
set(h.frfSel, 'Value', 1); set(h.normMag, 'Value', 0);
set([h.engaged h.motorDrive h.friction], 'Value', 0);
set(h.target, 'Value', 1); set(h.inputType, 'Value', 1);
set(h.amp, 'String', '5'); set(h.freq, 'String', '2'); set(h.tStep, 'String', '0.2');
set(h.x0, 'String', '40.9'); set(h.v0, 'String', '0'); set(h.tEnd, 'String', '3');
oscarScene('update', h.scene, 0, 0, false);
updateInputControls(fig);
refreshParamTable(fig);
refreshPlots(fig);
refreshFRF(fig);
refreshComparison(fig);
end

function onRun(fig)
setappdata(fig, 'playing', false);
app = getappdata(fig, 'app');
[in, target] = readInputs(fig);
set(fig, 'Pointer', 'watch'); drawnow;
if get(app.h.keepPrev, 'Value') && ~isempty(app.res)
    app.prevRes = app.res;
else
    app.prevRes = [];
end
try
    app.res = runTwin(app.p, in, target);
catch err
    app.res = [];
    errordlg(err.message, 'Simulation error');
end
set(fig, 'Pointer', 'arrow');
setappdata(fig, 'app', app);
refreshPlots(fig);
refreshComparison(fig);
showFrame(fig, 1);
end

function onPlay(fig)
app = getappdata(fig, 'app'); h = app.h;
if getappdata(fig, 'playing')
    setappdata(fig, 'playing', false);
    return;
end
if isempty(app.res), onRun(fig); app = getappdata(fig, 'app'); end
if isempty(app.res), return; end
setappdata(fig, 'playing', true);
set(h.play, 'String', 'Stop');
t = app.res.t;
t0 = tic;
while ishandle(fig) && getappdata(fig, 'playing')
    k = find(t >= toc(t0), 1);
    if isempty(k), break; end
    showFrame(fig, k);
    drawnow;
end
if ishandle(fig)
    setappdata(fig, 'playing', false);
    set(h.play, 'String', 'Play animation');
end
end

function showFrame(fig, k)
%SHOWFRAME  Move the animation and the digital displays to sample k.
app = getappdata(fig, 'app'); h = app.h;
if isempty(app.res), set(h.readout, 'String', ''); return; end
s = app.res.sig;
x  = pick(s, 'x', k);  ym = pick(s, 'ym', k);
oscarScene('update', h.scene, zeroIfNaN(x), zeroIfNaN(ym), app.res.p.engaged);
lines = {sprintf('t       = %8.3f  s', app.res.t(k))
         sprintf('x       = %8.2f  mm', 1000*x)
         sprintf('dx/dt   = %8.1f  mm/s', 1000*pick(s, 'v', k))
         sprintf('a true  = %8.3f  m/s^2', pick(s, 'aTrue', k))
         sprintf('a_hat   = %8.3f  m/s^2  (sensor)', pick(s, 'aSensor', k))
         sprintf('a_filt  = %8.3f  m/s^2  (RC)', pick(s, 'aFilt', k))
         sprintf('y_m     = %8.2f  mm', 1000*ym)};
set(h.readout, 'String', lines);
end

function v = pick(s, f, k)
% NaN when a signal is missing (its stage is a stub); shown as "NaN" in the display.
if isfield(s, f) && numel(s.(f)) >= k, v = s.(f)(k); else, v = NaN; end
end

function v = zeroIfNaN(v)
if isnan(v), v = 0; end
end

function onSelWEdit(fig)
app = getappdata(fig, 'app');
w = str2double(get(app.h.selW, 'String'));
if ~isnan(w) && w > 0
    app.selW = w; setappdata(fig, 'app', app);
    refreshFRFReadout(fig);
    refreshComparison(fig);
end
end

function onFRFClick(fig, ax)
app = getappdata(fig, 'app');
cp = get(ax, 'CurrentPoint');
w = cp(1, 1);
if w > 0
    app.selW = w; setappdata(fig, 'app', app);
    set(app.h.selW, 'String', sprintf('%.4g', w));
    refreshFRFReadout(fig);
    refreshComparison(fig);
end
end

function onImport(fig)
[f, pth] = uigetfile({'*.csv', 'Lab data (*.csv)'}, 'Import lab data', 'data');
if isequal(f, 0), return; end
file = fullfile(pth, f);
try
    d = loadLabData(file);
catch err
    errordlg(err.message, 'Import failed'); return;
end
role = 'sweep';
if strcmp(d.kind, 'time')
    choices = {'Lab 1: free response (disengaged)', 'Lab 2: powered step (engaged)'};
    [sel, ok] = listdlg('ListString', choices, 'SelectionMode', 'single', ...
        'Name', 'What is this recording?', 'ListSize', [260 60]);
    if ~ok, return; end
    roles = {'free', 'step'}; role = roles{sel};
end
doImport(fig, file, role);
end

function doImport(fig, file, role)
%DOIMPORT  Load a lab CSV into one of the roles: 'free', 'step' or 'sweep'.
app = getappdata(fig, 'app');
d = loadLabData(file);
d.tShift = 0;
if strcmp(role, 'free') && strcmp(d.kind, 'time')
    [~, k] = max(abs(d.x)); d.tShift = d.t(k);   % line the release up with t = 0
end
app.lab.(role) = d;
setappdata(fig, 'app', app);
refreshLabList(fig);
refreshPlots(fig);
refreshFRF(fig);
refreshComparison(fig);
end

function refreshLabList(fig)
app = getappdata(fig, 'app');
names = {'free', 'Lab 1 free'; 'step', 'Lab 2 step'; 'sweep', 'Lab 2 sweep'};
lines = {};
for k = 1:size(names, 1)
    d = app.lab.(names{k, 1});
    if ~isempty(d)
        lines{end+1} = sprintf('%s: %s (%s)', names{k, 2}, d.source, d.importedAt); %#ok<AGROW>
        if ~isempty(d.meta), lines{end+1} = ['   ' d.meta{1}]; end %#ok<AGROW>
    end
end
if isempty(lines), lines = {'No lab data loaded.'}; end
set(app.h.labList, 'String', lines);
end

function onExport(fig)
app = getappdata(fig, 'app');
if isempty(app.res), warndlg('Run a simulation first.', 'Nothing to export'); return; end
[f, pth] = uiputfile('*.csv', 'Export simulation', 'oscar_results.csv');
if isequal(f, 0), return; end
exportResults(app.res, fullfile(pth, f));
end

function onCheckMath(fig)
app = getappdata(fig, 'app');
r = runChecks();
st = {r.status};
summary = sprintf('%d passed, %d to do, %d failed.', sum(strcmp(st, 'PASS')), ...
    sum(strcmp(st, 'TODO')), sum(strcmp(st, 'FAIL')));
failed = {r(strcmp(st, 'FAIL')).name};
if ~isempty(failed), summary = [summary ' FAIL: ' strjoin(failed, ', ')]; end
todo = {r(strcmp(st, 'TODO')).name};
if ~isempty(todo), summary = [summary ' TODO: ' strjoin(todo, ', ')]; end
set(app.h.mathStatus, 'String', summary);
end

% =========================================================================
%  Plots
% =========================================================================
function refreshParamTable(fig)
app = getappdata(fig, 'app');
S = app.spec;
data = cell(size(S, 1), 4);
for k = 1:size(S, 1)
    data(k, :) = {S{k, 2}, app.p.(S{k, 1}) * S{k, 4}, S{k, 3}, S{k, 5}};
end
set(app.h.params, 'Data', data);
end

function refreshPlots(fig)
app = getappdata(fig, 'app'); h = app.h; res = app.res;
cla(h.axTime); cla(h.axAcc);
title(h.axTime, ''); title(h.axAcc, '');   % cla keeps titles: clear a stale 'Motor speed'
noLegend(h.axTime); noLegend(h.axAcc);
if isempty(res)
    set(h.stages, 'String', 'Press "Run simulation".');
    note(h.axTime, 'Press "Run simulation"'); note(h.axAcc, '');
    return;
end
s = res.sig; t = res.t;
hold(h.axTime, 'on'); hold(h.axAcc, 'on');
[tL, aL] = deal({});
switch res.target
    case 'motor'
        tL = plotIf(h.axTime, t, s, 'ym', 1000, '-', [0 0.3 0.8], 'y_m = r theta (sim)', tL);
        aL = plotIf(h.axAcc, t, s, 'omega', 1, '-', [0.8 0.3 0], 'omega motor speed', aL);
        ylabel(h.axTime, 'y_m [mm]'); ylabel(h.axAcc, 'omega [rad/s]');
        title(h.axAcc, 'Motor speed');
    case 'accel'
        aL = plotIf(h.axAcc, t, s, 'aTrue', 1, '-', [0 0.3 0.8], 'true accel. (input)', aL);
        aL = plotIf(h.axAcc, t, s, 'aSensor', 1, '-', [0.85 0.35 0], 'a_hat sensor', aL);
        ylabel(h.axAcc, 'a [m/s^2]');
        note(h.axTime, 'Accelerometer only: see the right-hand plot');
    case 'rc'
        aL = plotIf(h.axAcc, t, s, 'vin', 1, '-', [0 0.3 0.8], 'v_in', aL);
        aL = plotIf(h.axAcc, t, s, 'vf', 1, '-', [0.5 0 0.6], 'v_f (filtered)', aL);
        ylabel(h.axAcc, 'signal');
        note(h.axTime, 'RC filter only: see the right-hand plot');
    otherwise
        pr = app.prevRes;
        if ~isempty(pr) && isfield(pr.sig, 'x')
            plot(h.axTime, pr.t, 1000*pr.sig.x, '-', 'Color', [0.65 0.65 0.65], 'LineWidth', 2.5);
            tL{end+1} = 'previous run';
        end
        tL = plotIf(h.axTime, t, s, 'x', 1000, '-', [0 0.3 0.8], 'x simulation (digital twin)', tL);
        if res.p.engaged
            tL = plotIf(h.axTime, t, s, 'ym', 1000, ':', [0.4 0.4 0.4], 'y_m input', tL);
        end
        if get(h.overlay, 'Value')
            for role = {'free', 'step'}
                d = app.lab.(role{1});
                if ~isempty(d)
                    plot(h.axTime, d.t - d.tShift, 1000*d.x, 'o--', 'Color', [0.85 0.1 0.1], ...
                        'MarkerSize', 4);
                    tL{end+1} = sprintf('experiment: %s', d.source); %#ok<AGROW>
                end
            end
        end
        ylabel(h.axTime, 'x [mm]');
        if ~isempty(pr)
            f = lastSensorField(pr.sig);
            if ~isempty(f)
                plot(h.axAcc, pr.t, pr.sig.(f), '-', 'Color', [0.65 0.65 0.65], 'LineWidth', 2.5);
                aL{end+1} = ['previous run: ' f];
            end
        end
        aL = plotIf(h.axAcc, t, s, 'aTrue', 1, '-', [0 0.3 0.8], 'true acceleration', aL);
        aL = plotIf(h.axAcc, t, s, 'aSensor', 1, '-', [0.85 0.35 0], 'accelerometer output', aL);
        aL = plotIf(h.axAcc, t, s, 'aFilt', 1, '-', [0.5 0 0.6], 'filtered output (RC)', aL);
        ylabel(h.axAcc, 'a [m/s^2]');
end
hold(h.axTime, 'off'); hold(h.axAcc, 'off');
xlabel(h.axTime, 't [s]'); xlabel(h.axAcc, 't [s]');
grid(h.axTime, 'on'); grid(h.axAcc, 'on');
if ~isempty(tL), legend(h.axTime, tL, 'Location', 'northeast', 'Interpreter', 'none'); end
if ~isempty(aL), legend(h.axAcc, aL, 'Location', 'northeast', 'Interpreter', 'none'); end

% Stage report, and a note on any plot whose stage is still a stub.
msg = {};
for k = 1:size(res.stages, 1)
    msg{end+1} = sprintf('%s: %s %s', res.stages{k, :}); %#ok<AGROW>
    if ~strcmp(res.stages{k, 2}, 'OK')
        if any(strcmp(res.stages{k, 1}, {'Accelerometer', 'RC filter'}))
            note(h.axAcc, res.stages{k, 3});
        else
            note(h.axTime, res.stages{k, 3}); note(h.axAcc, res.stages{k, 3});
        end
    end
end
set(h.stages, 'String', msg);
end

function L = plotIf(ax, t, s, f, scale, style, col, label, L)
if isfield(s, f) && numel(s.(f)) == numel(t)
    plot(ax, t, scale * s.(f), style, 'Color', col, 'LineWidth', 1.2);
    L{end+1} = label;
end
end

function noLegend(ax)
% legend(ax,'off') errors in Octave when the axes are empty.
try, legend(ax, 'off'); catch, end
end

function note(ax, msg)
if isempty(msg), return; end
text(ax, 0.5, 0.5, msg, 'Units', 'normalized', 'HorizontalAlignment', 'center', ...
    'Color', [0.45 0.45 0.45], 'FontSize', 10, 'Interpreter', 'none', ...
    'BackgroundColor', [1 1 1]);
end

function refreshFRF(fig)
app = getappdata(fig, 'app'); h = app.h;
key = app.frfKeys{get(h.frfSel, 'Value')};
f = frfForSubsystem(key, app.p);
app.frf = f;
setappdata(fig, 'app', app);
axs = [h.axMag h.axPhase h.axPoles];
for a = axs, cla(a); noLegend(a); end
if ~f.ok
    for a = axs, note(a, f.message); end
    set(h.frfReadout, 'String', ''); set(h.orderNote, 'String', '');
    return;
end
normalize = get(h.normMag, 'Value') && isfinite(f.H0) && f.H0 ~= 0;
sweep = app.lab.sweep;
overlay = ~isempty(sweep) && any(strcmp(key, {'cartForce', 'cartMotor'})) && get(h.overlay, 'Value');
if overlay, normalize = isfinite(f.H0) && f.H0 ~= 0; end   % units differ: compare shapes
mag = abs(f.H);
if normalize, mag = mag / abs(f.H0); end
ph = unwrap(angle(f.H)) * 180/pi;

loglog(h.axMag, f.w, mag, '-', 'Color', [0 0.3 0.8], 'LineWidth', 1.4);
semilogx(h.axPhase, f.w, ph, '-', 'Color', [0 0.3 0.8], 'LineWidth', 1.4);
if overlay
    hold(h.axMag, 'on'); hold(h.axPhase, 'on');
    [~, i0] = min(sweep.w);
    loglog(h.axMag, sweep.w, abs(sweep.ratio) / abs(sweep.ratio(i0)), 'o', 'Color', [0.85 0.1 0.1]);
    semilogx(h.axPhase, sweep.w, sweep.phaseDeg, 'o', 'Color', [0.85 0.1 0.1]);
    legend(h.axMag, {'digital twin (normalized)', 'Lab 2 X/U (normalized shape)'}, 'Location', 'southwest');
    hold(h.axMag, 'off'); hold(h.axPhase, 'off');
end
xlabel(h.axMag, 'w [rad/s]'); xlabel(h.axPhase, 'w [rad/s]');
if normalize, ylabel(h.axMag, '|H| / |H(0)|'); else, ylabel(h.axMag, f.yLabel); end
ylabel(h.axPhase, 'phase [deg]');
title(h.axMag, f.label, 'Interpreter', 'none', 'FontSize', 9);
grid(h.axMag, 'on'); grid(h.axPhase, 'on');
xlim(h.axMag, f.wRange); xlim(h.axPhase, f.wRange);

pl = f.poles;
plot(h.axPoles, real(pl), imag(pl), 'x', 'Color', [0.85 0.1 0.1], 'MarkerSize', 10, 'LineWidth', 2);
hold(h.axPoles, 'on');
lim = max([abs(pl(:)); 1]) * 1.2;
line([-lim lim], [0 0], 'Parent', h.axPoles, 'Color', [0.6 0.6 0.6]);
line([0 0], [-lim lim], 'Parent', h.axPoles, 'Color', [0.6 0.6 0.6]);
hold(h.axPoles, 'off');
axis(h.axPoles, [-lim lim*0.25 -lim lim]);
xlabel(h.axPoles, 'Re(s) [rad/s]'); ylabel(h.axPoles, 'Im(s) [rad/s]');
title(h.axPoles, 's-plane poles', 'FontSize', 9); grid(h.axPoles, 'on');

% Clicking anywhere on the magnitude or phase axes selects that frequency.
set([h.axMag h.axPhase], 'ButtonDownFcn', @(src, e) onFRFClick(fig, src));
set(get(h.axMag, 'Children'), 'HitTest', 'off');
set(get(h.axPhase, 'Children'), 'HitTest', 'off');

if isempty(app.selW) || app.selW < f.wRange(1) || app.selW > f.wRange(2)
    app.selW = defaultSelW(f);
    setappdata(fig, 'app', app);
    set(h.selW, 'String', sprintf('%.4g', app.selW));
end
refreshFRFReadout(fig);
end

function w = defaultSelW(f)
% Start at the -90 degree crossing when there is one, else mid-range.
ph = unwrap(angle(f.H)) * 180/pi;
k = find(ph <= -90, 1);
if isempty(k), w = sqrt(prod(f.wRange)); else, w = f.w(k); end
end

function refreshFRFReadout(fig)
app = getappdata(fig, 'app'); h = app.h; f = app.frf;
if isempty(f) || ~f.ok || isempty(app.selW), return; end
w = app.selW;
try
    H = evalFRF(f.num, f.den, w);
catch err
    set(h.frfReadout, 'String', err.message); return;
end
% Mark the point on both plots.
for ax = [h.axMag h.axPhase]
    delete(findobj(ax, 'Tag', 'selPoint'));
end
mag = abs(H); if get(h.normMag, 'Value') && isfinite(f.H0) && f.H0 ~= 0, mag = mag/abs(f.H0); end
hold(h.axMag, 'on');
mk1 = plot(h.axMag, w, mag, 'o', 'MarkerFaceColor', [1 0.8 0], 'Color', 'k', 'MarkerSize', 8, 'Tag', 'selPoint');
hold(h.axMag, 'off');
phAll = unwrap(angle(f.H)) * 180/pi;
phSel = interp1(f.w, phAll, w);
hold(h.axPhase, 'on');
mk2 = plot(h.axPhase, w, phSel, 'o', 'MarkerFaceColor', [1 0.8 0], 'Color', 'k', 'MarkerSize', 8, 'Tag', 'selPoint');
hold(h.axPhase, 'off');
set([mk1 mk2], 'HitTest', 'off', 'HandleVisibility', 'off');   % not in legends

lines = {sprintf('w = %.4g rad/s   f = %.4g Hz   |H| = %.4g   phase = %.1f deg', ...
    w, w/(2*pi), abs(H), phSel)};
if f.secondOrderPrototype && isfinite(f.H0) && f.H0 ~= 0
    Hn = H / f.H0;
    try
        e = pointwiseEstimate(w, Hn);
        if e.valid
            lines{end+1} = sprintf('normalized |H/H(0)| = %.4g   a = %.4g   b = %.4g', abs(Hn), e.a, e.b);
            lines{end+1} = sprintf('wn_est = %.4g rad/s   zeta_est = %.4g', e.wnEst, e.zetaEst);
        else
            lines{end+1} = sprintf('1 - a <= 0 at this point: estimate not valid (a = %.4g)', e.a);
        end
        lines{end+1} = 'Valid for the ideal normalized 2nd-order prototype only (outline 7.3).';
    catch err
        lines{end+1} = stubMessage(err);
    end
else
    lines{end+1} = 'Pointwise 2nd-order formulas do NOT apply to this subsystem';
    lines{end+1} = '(not a normalized 2nd-order low-pass: integrator or 1st order).';
end
set(h.frfReadout, 'String', lines);

try
    o = likelyOrder(f.w, f.H);
    set(h.orderNote, 'String', sprintf('Likely order: %d. %s', o.order, o.reason));
catch err
    set(h.orderNote, 'String', ['Likely order: ' stubMessage(err)]);
end
end

function m = stubMessage(err)
if isNotImplemented(err)
    stub = regexp(err.message, '^(\w+) is not', 'tokens', 'once');
    m = sprintf('waiting on math/%s.m', stub{1});
else
    m = ['error: ' err.message];
end
end

% =========================================================================
%  Model comparison table (outline section 9)
% =========================================================================
function refreshComparison(fig)
app = getappdata(fig, 'app');
rows = cell(6, 4);

% 1. Lab 1 free response
rows(1, :) = {'Lab 1: disengaged, free', '', '', 'import a Lab 1 free-response CSV'};
if ~isempty(app.lab.free)
    rows(1, :) = idRow('Lab 1: disengaged, free', @() logDecrement(app.lab.free.t, app.lab.free.x), ...
        @(o) sprintf('log dec, %d peaks. %s', numel(o.peakTimes), o.note));
end

% 2. Lab 2 step
rows(2, :) = {'Lab 2: engaged, step', '', '', 'import a Lab 2 step CSV'};
if ~isempty(app.lab.step)
    d = app.lab.step;
    tS = d.t(1);
    if ~isempty(d.u), k = find(abs(d.u - d.u(1)) > 0, 1); if ~isempty(k), tS = d.t(k); end; end
    rows(2, :) = idRow('Lab 2: engaged, step', @() stepMetrics(d.t, d.x, tS), ...
        @(o) stepNote(o));
end

% 3. Ideal normalized second-order FRF at the selected frequency
rows(3, :) = {'Ideal normalized 2nd-order FRF', '', '', 'select a 2nd-order subsystem'};
f = app.frf;
if ~isempty(f) && f.ok && f.secondOrderPrototype && ~isempty(app.selW)
    w = app.selW;
    rows(3, :) = idRow('Ideal normalized 2nd-order FRF', ...
        @() renameEst(pointwiseEstimate(w, evalFRF(f.num, f.den, w) / f.H0)), ...
        @(o) sprintf('pointwise at w = %.3g rad/s', w));
end

% 4. Lab 2 PWM-to-displacement FRF
rows(4, :) = {'Lab 2: PWM-to-displacement FRF', '', '', 'import a Lab 2 sweep CSV'};
if ~isempty(app.lab.sweep)
    s = app.lab.sweep;
    if all(isnan(s.phaseDeg))
        rows(4, :) = {'Lab 2: PWM-to-displacement FRF', 'n/a', 'n/a', 'no phase data: not identifiable'};
    else
        [~, i0] = min(s.w);
        target = app.selW; if isempty(target), target = median(s.w); end
        [~, k] = min(abs(s.w - target));
        Hm = (abs(s.ratio(k)) / abs(s.ratio(i0))) * exp(1j * s.phaseDeg(k) * pi/180);
        rows(4, :) = idRow('Lab 2: PWM-to-displacement FRF', @() renameEst(pointwiseEstimate(s.w(k), Hm)), ...
            @(o) sprintf('model-dependent: ideal 2nd order at %.3g Hz; X/U is not X/F', s.f(k)));
    end
end

% 5. Digital twin parameters
cfg = 'disengaged'; if app.p.engaged, cfg = 'engaged'; end
rows(5, :) = idRow(['Digital twin parameters (' cfg ')'], @() twinParams(app.p), ...
    @(o) 'sqrt(k/m) and c/(2 sqrt(mk)) from the table');

% 6. Digital twin simulated free response
rows(6, :) = {'Digital twin: simulated free resp.', '', '', 'run a free response of the cart'};
res = app.res;
if ~isempty(res) && strcmp(res.in.type, 'free') && isfield(res.sig, 'x')
    rows(6, :) = idRow('Digital twin: simulated free resp.', @() logDecrement(res.t, res.sig.x), ...
        @(o) 'log dec of simulated x(t); = row 5 if friction OFF');
end
set(app.h.compare, 'Data', rows);
end

function row = idRow(label, compute, evidence)
try
    o = compute();
    if isfield(o, 'valid') && ~o.valid || isfield(o, 'applicable') && ~o.applicable
        row = {label, 'n/a', 'n/a', ['not reliably identifiable. ' evidence(o)]};
    else
        row = {label, sprintf('%.4g', o.wn), sprintf('%.4g', o.zeta), evidence(o)};
    end
catch err
    row = {label, '', '', stubMessage(err)};
end
end

function o = renameEst(e)
o = e; o.wn = e.wnEst; o.zeta = e.zetaEst;
end

function o = twinParams(p)
n = naturalParams(p);
if p.engaged, o = struct('wn', n.wn1, 'zeta', n.zeta1);
else,         o = struct('wn', n.wn0, 'zeta', n.zeta0); end
end

function s = stepNote(o)
s = sprintf('PO = %.1f%%. %s', o.PO, o.note);
end

% =========================================================================
%  Demo scenes (framework/demoScenes.m) and layout helpers
% =========================================================================
function onPlayScene(fig)
app = getappdata(fig, 'app');
applyScene(fig, get(app.h.sceneSel, 'Value'));
end

function applyScene(fig, k)
%APPLYSCENE  Reset, set up scene k from demoScenes, and run it.
scenes = demoScenes();
sc = scenes(k);
onReset(fig);
app = getappdata(fig, 'app'); h = app.h;
set(h.sceneSel, 'Value', k);

% Configuration and parameters
app.p.engaged = sc.engaged; app.p.motorDrive = sc.motorDrive; app.p.frictionOn = sc.frictionOn;
app.p = overrideParams(app.p, sc.p);
if ~isnan(sc.zeta)
    % zeta = c/(2 sqrt(m k))  ->  c0 = 2 zeta sqrt(m k), k for this configuration
    kk = app.p.k0 + app.p.engaged * app.p.kc;
    app.p.c0 = 2 * sc.zeta * sqrt(app.p.m * kk);
end
app.selW = sc.selW;
setappdata(fig, 'app', app);
syncToggles(fig);

% Input boxes
set(h.target, 'Value', find(strcmp(app.targets, sc.target)));
set(h.inputType, 'Value', find(strcmp(app.inputTypes, sc.input)));
set(h.amp, 'String', num2str(sc.amp));   set(h.freq, 'String', num2str(sc.freq));
set(h.tStep, 'String', num2str(sc.tStep)); set(h.x0, 'String', num2str(sc.x0));
set(h.v0, 'String', num2str(sc.v0));     set(h.tEnd, 'String', num2str(sc.tEnd));
set(h.frfSel, 'Value', find(strcmp(app.frfKeys, sc.frf)));
set(h.normMag, 'Value', sc.normMag);
if ~isempty(sc.selW), set(h.selW, 'String', sprintf('%.4g', sc.selW)); end

set(h.overlay, 'Value', ~isempty(sc.labFree));   % only show lab data when the scene uses it
if ~isempty(sc.labFree)
    root = fileparts(mfilename('fullpath'));
    f = fullfile(root, sc.labFree);
    if exist(f, 'file'), doImport(fig, f, 'free'); end
end
updateInputControls(fig);
refreshParamTable(fig);
refreshFRF(fig);
onRun(fig);

if ~isempty(sc.then)                     % before/after comparison
    set(h.keepPrev, 'Value', 1);
    app = getappdata(fig, 'app');
    app.p = overrideParams(app.p, sc.then);
    if isempty(sc.selW), app.selW = []; end       % follow the new -90 degree crossing
    setappdata(fig, 'app', app);
    syncToggles(fig);
    refreshParamTable(fig);
    refreshFRF(fig);
    onRun(fig);
end
set(h.mathStatus, 'String', sc.caption);
end

function p = overrideParams(p, o)
if isempty(o), return; end
f = fieldnames(o);
for k = 1:numel(f), p.(f{k}) = o.(f{k}); end
end

function syncToggles(fig)
%SYNCTOGGLES  Make the checkboxes and animation match app.p.
app = getappdata(fig, 'app'); h = app.h;
set(h.engaged, 'Value', app.p.engaged);
set(h.motorDrive, 'Value', app.p.motorDrive);
set(h.friction, 'Value', app.p.frictionOn);
oscarScene('update', h.scene, 0, 0, app.p.engaged);
end

function f = lastSensorField(sig)
% The most processed acceleration signal available in a previous run.
f = '';
for c = {'aFilt', 'aSensor', 'aTrue'}
    if isfield(sig, c{1}), f = c{1}; return; end
end
end

function fitColumns(fig)
%FITCOLUMNS  Share each table's width between its columns (any screen size).
if ~ishandle(fig), return; end
app = getappdata(fig, 'app');
if isempty(app), return; end
fit(app.h.params,  [0.42 0.17 0.17 0.24]);
fit(app.h.compare, [0.31 0.11 0.11 0.47]);
end

function fit(tbl, frac)
pos = getpixelposition(tbl);
w = max(pos(3) - 24, 100);                     % leave room for the scroll bar
set(tbl, 'ColumnWidth', num2cell(max(30, floor(w * frac))));
end
