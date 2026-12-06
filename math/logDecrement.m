function out = logDecrement(t, x)
%LOGDECREMENT  Identify damping from a measured or simulated FREE response.
%   Checkpoint 1 (outline section 5): use successive peaks.
%
%   Typical method (you may choose another, e.g. half-swings, if you explain it):
%     1. Find successive positive peaks x1, x2, ... and their times.
%     2. Td    = mean time between successive peaks       [s]
%        wd    = 2*pi/Td                                  [rad/s]
%     3. delta = (1/n) * ln(x1 / x(n+1))                  [-]
%     4. zeta  = delta / sqrt(4*pi^2 + delta^2)           [-]
%     5. wn    = wd / sqrt(1 - zeta^2)                    [rad/s]
%   Measure displacement about the final resting value if it is not zero,
%   and only use clearly visible peaks (e.g. larger than 5% of the first
%   one): tiny late peaks are dominated by noise, friction and offset.
%   Dry friction makes delta depend on amplitude: say so in the report.
%
%   Inputs:  t   time vector [s]
%            x   displacement vector [m], same length as t
%   Output:  out struct with fields
%              .Td, .wd, .delta, .zeta, .wn     (numbers; NaN if not identifiable)
%              .peakTimes, .peakValues          (the peaks you used)
%              .valid  true if there were enough oscillation peaks
%              .note   short text explaining any limitation
%
%   Check:   checks/check_logDecrement.m

t = t(:);  x = x(:);

% Default "not identifiable" result, filled in below if there are peaks.
out = struct('Td', NaN, 'wd', NaN, 'delta', NaN, 'zeta', NaN, 'wn', NaN, ...
             'peakTimes', [], 'peakValues', [], 'valid', false, 'note', '');

% 1) Measure about the final resting position. Real OSCAR stops a few mm
%    off zero because of dry friction, so use the mean of the last 5% of
%    the record as the "zero".
nEnd = max(1, round(0.05*numel(x)));
xr   = x - mean(x(end-nEnd+1:end));

% 2) Find positive peaks: a sample bigger than both neighbours.
iPk = find(xr(2:end-1) > xr(1:end-2) & xr(2:end-1) >= xr(3:end) & xr(2:end-1) > 0) + 1;

% Only keep clearly visible peaks (bigger than 5% of the largest one).
if ~isempty(iPk)
    iPk = iPk(xr(iPk) > 0.05*max(xr(iPk)));
end

if numel(iPk) < 2
    out.note = 'Fewer than two clear positive peaks: the response does not oscillate enough, so zeta and wn are not reliably identifiable.';
    return
end

tp = t(iPk);  xp = xr(iPk);
n  = numel(xp) - 1;              % number of full cycles between first and last peak

% 3) Damped period and damped frequency from the peak spacing.
out.Td = (tp(end) - tp(1)) / n;  % mean time between successive peaks
out.wd = 2*pi / out.Td;

% 4) Log decrement over n cycles, then zeta and wn.
out.delta = (1/n) * log(xp(1) / xp(end));
out.zeta  = out.delta / sqrt(4*pi^2 + out.delta^2);
out.wn    = out.wd / sqrt(1 - out.zeta^2);

out.peakTimes  = tp;
out.peakValues = xp;
out.valid = true;
out.note  = sprintf('Used %d peaks measured about the final value. With dry friction, delta changes with amplitude, so this is an average over these peaks.', numel(xp));
end
