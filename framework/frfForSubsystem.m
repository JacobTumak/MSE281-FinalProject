function f = frfForSubsystem(key, p)
%FRFFORSUBSYSTEM  Frequency response, poles and labels for one linear subsystem.
%
%   key: 'cartForce' | 'cartMotor' | 'motor' | 'accel' | 'rc'
%   Uses the team's tf*.m and evalFRF.m; this file only picks frequency
%   ranges, calls them, and finds poles with roots().
%
%   f.ok, f.message        false + reason if a math function is still a stub
%   f.w, f.H               frequency [rad/s] and complex response
%   f.num, f.den, f.poles
%   f.label, f.yLabel      text for the plots
%   f.H0                   DC gain (Inf for an integrator) used to normalize
%   f.secondOrderPrototype true when the ideal pointwise formulas can apply

info = subsystemInfo(key);
f = info;
f.ok = false; f.message = '';
f.num = []; f.den = []; f.poles = []; f.H = []; f.H0 = NaN;
f.w = logspace(log10(info.wRange(1)), log10(info.wRange(2)), 600);
try
    switch key
        case 'cartForce', [num, den] = tfCart(p, 'force');
        case 'cartMotor', [num, den] = tfCart(p, 'motor');
        case 'motor',     [num, den] = tfMotor(p);
        case 'accel',     [num, den] = tfAccelerometer(p);
        case 'rc',        [num, den] = tfRCFilter(p);
    end
    f.num = num; f.den = den;
    f.poles = roots(den);
    f.H = evalFRF(num, den, f.w);
    if abs(den(end)) > 0
        f.H0 = num(end) / den(end);
    else
        f.H0 = Inf;                 % pole at s = 0 (integrator)
    end
    f.ok = true;
catch err
    if isNotImplemented(err)
        stub = regexp(err.message, '^(\w+) is not', 'tokens', 'once');
        f.message = sprintf('Waiting on math/%s.m', stub{1});
    else
        f.message = err.message;
    end
end
end

function s = subsystemInfo(key)
switch key
    case 'cartForce'
        s = mk('Cart, disengaged: X/F (force input)', '|X/F| [m/N]', [1 1e3], true);
    case 'cartMotor'
        s = mk('Cart, engaged: X/Y_m (motor-side input)', '|X/Y_m| [-]', [1 1e3], true);
    case 'motor'
        s = mk('DC motor: Y_m/U (command to cable)', '|Y_m/U| [m per unit u]', [0.1 1e3], false);
    case 'accel'
        s = mk('Accelerometer: a_hat / x''''', '|A_hat/A| [-]', [10 1e4], true);
    case 'rc'
        s = mk('RC filter: V_f / V_in', '|V_f/V_in| [-]', [1 1e4], false);
end
end

function s = mk(label, yLabel, wRange, proto)
s = struct('label', label, 'yLabel', yLabel, 'wRange', wRange, ...
    'secondOrderPrototype', proto);
end
