function out = stepMetrics(t, x, tStep)
%STEPMETRICS  Time-domain identification from a STEP response.
%   Checkpoint 2 (outline section 6).
%
%   Only valid when the response looks like a normalized underdamped
%   second-order step (overshoots, then oscillates about a final value).
%     PO    = (x_peak - x_final) / (x_final - x_initial) * 100     [%]
%     zeta  = -ln(PO/100) / sqrt(pi^2 + ln(PO/100)^2)
%     Td    = time between the first two peaks  ->  wd = 2*pi/Td
%     wn    = wd / sqrt(1 - zeta^2)
%   If there is no overshoot (monotonic / friction-limited), set
%   applicable = false, zeta = wn = NaN, and explain in .note.
%
%   Inputs:  t      time vector [s]
%            x      displacement [m]
%            tStep  time at which the step was applied [s]
%   Output:  out struct with fields
%              .x0, .xFinal      initial and final displacement [m]
%              .PO               percent overshoot [%] (0 if none)
%              .tPeak            time of first peak after tStep [s] (NaN if none)
%              .Td               damped period [s] (NaN if fewer than 2 peaks)
%              .zeta, .wn        estimates (NaN if not applicable)
%              .applicable       true/false
%              .note             short explanation
%
%   Check:   checks/check_stepMetrics.m

t = t(:);  x = x(:);

% ---- defaults (nothing identifiable) ----
out = struct('x0', NaN, 'xFinal', NaN, 'PO', 0, 'tPeak', NaN, 'Td', NaN, ...
             'zeta', NaN, 'wn', NaN, 'applicable', false, 'note', '');

POmin = 1;          % [%] overshoot below this is treated as "no overshoot"
tailFrac = 0.10;    % fraction of record at the end used for the final value

% ---- initial and final values ----
pre = t < tStep;
if any(pre)
    out.x0 = mean(x(pre));               % average of the record before the step
else
    out.x0 = x(1);
end
nTail = max(1, round(tailFrac*numel(x)));
out.xFinal = mean(x(end-nTail+1:end));   % settled value (end of record)

stepSize = out.xFinal - out.x0;
if abs(stepSize) < eps || isnan(stepSize)
    out.note = 'No net change between initial and final value: step size is zero, nothing to identify.';
    return
end

% Work in the direction of the step so overshoot is always a positive peak.
sgn = sign(stepSize);
y = sgn*(x - out.x0);         % 0 at start, +|stepSize| at the end
yFinal = abs(stepSize);

% ---- find local maxima after the step (no toolbox needed) ----
post = t >= tStep;
idx = find(post);
idx = idx(idx > 1 & idx < numel(y));
isPk = y(idx) > y(idx-1) & y(idx) >= y(idx+1);
pk = idx(isPk);
pk = pk(y(pk) > yFinal);      % only peaks that are ABOVE the final value (overshoot)

if isempty(pk)
    out.note = ['No overshoot: response is monotonic or friction-limited, so the ' ...
                'textbook second-order step formulas do not apply. Describe rise/' ...
                'settling time and compare trial simulations instead.'];
    return
end

% ---- percent overshoot from the first peak ----
out.tPeak = t(pk(1));
out.PO = (y(pk(1)) - yFinal)/yFinal*100;

if out.PO < POmin
    out.PO = out.PO;      % keep the measured value, but call it too small to trust
    out.note = sprintf(['Overshoot (%.2f%%) is below %.0f%%: too small to separate from ' ...
                        'noise, friction and offset. zeta not reliably identifiable.'], out.PO, POmin);
    return
end

% ---- damping ratio from overshoot ----
L = log(out.PO/100);
out.zeta = -L/sqrt(pi^2 + L^2);
out.applicable = true;

% ---- damped period from the first two peaks, then wn ----
% Second peak must also overshoot visibly (>5% of first overshoot) to be trusted.
firstOS = y(pk(1)) - yFinal;
pk2 = pk(2:end);
pk2 = pk2(y(pk2) - yFinal > 0.05*firstOS);
if ~isempty(pk2)
    out.Td = t(pk2(1)) - t(pk(1));
    wd = 2*pi/out.Td;
    out.wn = wd/sqrt(1 - out.zeta^2);
    out.note = sprintf(['Underdamped step: zeta from overshoot, wn from first two peaks. ' ...
                        'Assumes a normalized 2nd-order step; dry friction can bias these.']);
else
    out.wn = NaN;
    out.note = ['Overshoot found (zeta estimated) but fewer than two clear peaks, ' ...
                'so Td and wn are not identifiable from this record.'];
end
end
