function res = runTwin(p, in, target)
%RUNTWIN  Integrate the digital twin (or one subsystem) with ode45.
%
%   res = runTwin(p, in, target)
%
%   p       parameter struct (defaultParams)
%   in      input struct:
%             .type   'free' | 'step' | 'sine'
%             .amp    amplitude in SI units of the driven input (see below)
%             .freqHz sine frequency [Hz]
%             .tStep  step time [s]
%             .x0,.v0 initial cart displacement [m] and velocity [m/s]
%             .tEnd   simulation length [s]
%   target  'twin'  cart -> accelerometer -> RC filter (the full chain)
%           'cart'  cart only
%           'motor' DC motor only           (input = command u)
%           'accel' accelerometer only      (input = true acceleration [m/s^2])
%           'rc'    RC filter only          (input = vin)
%
%   What drives the cart:
%     disengaged             -> input is a force F(t) [N]
%     engaged                -> input is the motor-side displacement y_m(t) [m]
%     engaged + p.motorDrive -> input is the motor command u(t); y_m = rM*theta
%                               from the motor model (IDEALIZED: no cable-load
%                               feedback on the motor).
%
%   This file contains NO physics. Every equation is in math/. Each stage is
%   wrapped so a stub only skips that stage (see res.stages).
%
%   res.t       time vector [s] (column)
%   res.sig     struct of signals (columns, SI units); only filled stages appear
%   res.stages  N x 3 cell: {stage name, 'OK'|'TODO'|'ERROR', message}

if nargin < 3, target = 'twin'; end
N = max(501, round(in.tEnd * 1000) + 1);           % 1 ms output grid
t = linspace(0, in.tEnd, N)';
res = struct('t', t, 'target', target, 'p', p, 'in', in, 'sig', struct());
res.stages = cell(0, 3);
opts = odeset('RelTol', 1e-6, 'AbsTol', 1e-9, 'MaxStep', min(0.005, in.tEnd/200));

g = inputShape(in);                                 % g(t): the chosen input signal
res.sig.input = g(t);

switch target
    case 'motor'
        [ok, S, res] = stage(res, 'DC motor', 'motorDeriv', ...
            @() solve(@(tt, s) motorDeriv(tt, s, p, g), t, [0; 0], opts));
        if ok
            res.sig.u = g(t);
            res.sig.theta = S(:, 1);
            res.sig.omega = S(:, 2);
            res.sig.ym = p.rM * S(:, 1);            % cable displacement y_m = r*theta
        end

    case 'accel'
        [ok, S, res] = stage(res, 'Accelerometer', 'accelerometerDeriv', ...
            @() solve(@(tt, s) accelerometerDeriv(tt, s, p, g), t, [0; 0], opts));
        res.sig.aTrue = g(t);
        if ok, res.sig.aSensor = -p.wa^2 * S(:, 1); end   % calibrated output a_hat = -wa^2 z

    case 'rc'
        [ok, V, res] = stage(res, 'RC filter', 'rcFilterDeriv', ...
            @() solve(@(tt, v) rcFilterDeriv(tt, v, p, g), t, 0, opts));
        res.sig.vin = g(t);
        if ok, res.sig.vf = V(:, 1); end

    otherwise   % 'twin' or 'cart'
        % ---- 1. what drives the cart --------------------------------------
        if p.engaged
            if p.motorDrive
                [ok, S, res] = stage(res, 'DC motor (drives y_m)', 'motorDeriv', ...
                    @() solve(@(tt, s) motorDeriv(tt, s, p, g), t, [0; 0], opts));
                if ~ok, return; end
                res.sig.u = g(t);
                res.sig.ym = p.rM * S(:, 1);
                ym = @(tt) interp1(t, res.sig.ym, tt, 'linear', 'extrap');
            else
                ym = g;
                res.sig.ym = g(t);
            end
            deriv = @(tt, s) cartEngagedDeriv(tt, s, p, ym);
            fname = 'cartEngagedDeriv';
        else
            deriv = @(tt, s) cartDisengagedDeriv(tt, s, p, g);
            res.sig.F = g(t);
            fname = 'cartDisengagedDeriv';
        end

        % ---- 2. cart --------------------------------------------------------
        [ok, S, res] = stage(res, 'Cart', fname, ...
            @() solve(deriv, t, [in.x0; in.v0], opts));
        if ~ok, return; end
        res.sig.x = S(:, 1);
        res.sig.v = S(:, 2);
        % True acceleration: evaluate the team's own derivative at each sample.
        a = zeros(N, 1);
        for k = 1:N
            ds = deriv(t(k), S(k, :)');
            a(k) = ds(2);
        end
        res.sig.aTrue = a;
        if strcmp(target, 'cart'), return; end

        % ---- 3. accelerometer driven by the true acceleration --------------
        aFun = @(tt) interp1(t, a, tt, 'linear', 'extrap');
        [ok, Z, res] = stage(res, 'Accelerometer', 'accelerometerDeriv', ...
            @() solve(@(tt, s) accelerometerDeriv(tt, s, p, aFun), t, [0; 0], opts));
        if ~ok, return; end
        res.sig.aSensor = -p.wa^2 * Z(:, 1);        % calibrated output a_hat = -wa^2 z

        % ---- 4. RC filter on the sensor output ------------------------------
        vin = @(tt) interp1(t, res.sig.aSensor, tt, 'linear', 'extrap');
        [ok, V, res] = stage(res, 'RC filter', 'rcFilterDeriv', ...
            @() solve(@(tt, v) rcFilterDeriv(tt, v, p, vin), t, 0, opts));
        if ok, res.sig.aFilt = V(:, 1); end
end
end

% -------------------------------------------------------------------------
function g = inputShape(in)
switch in.type
    case 'step'
        g = @(t) in.amp * (t >= in.tStep);
    case 'sine'
        g = @(t) in.amp * sin(2*pi*in.freqHz*t);
    otherwise                                   % free response: no input
        g = @(t) 0 * t;
end
end

function S = solve(f, t, s0, opts)
[~, S] = ode45(f, t, s0, opts);
end

function [ok, out, res] = stage(res, label, fname, fn)
%STAGE  Run one integration stage and record OK / TODO / ERROR.
out = [];
try
    out = fn();
    ok = true;
    res.stages(end+1, :) = {label, 'OK', ''};
catch err
    ok = false;
    if isNotImplemented(err)
        stub = regexp(err.message, '^(\w+) is not', 'tokens', 'once');
        if isempty(stub), stub = {fname}; end
        res.stages(end+1, :) = {label, 'TODO', sprintf('waiting on math/%s.m', stub{1})};
    else
        res.stages(end+1, :) = {label, 'ERROR', sprintf('%s: %s', fname, err.message)};
    end
end
end
