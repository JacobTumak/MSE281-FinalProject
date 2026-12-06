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
% Method: peak-to-peak heights of half-swings, the same method as our
% Lab 1 report (Experiment C worked example). A top-to-bottom height does
% not depend on where "zero" is, so the cart stopping a few mm off zero
% (dry friction) does not affect it.

% Default "not identifiable" result, filled in below if there are swings.
out = struct('Td', NaN, 'wd', NaN, 'delta', NaN, 'zeta', NaN, 'wn', NaN, ...
             'peakTimes', [], 'peakValues', [], 'valid', false, 'note', '');
N = numel(x);
if N < 3
    out.note = 'Too few points to find swings: not reliably identifiable.';
    return
end

% 1) Find the turning points (tops and bottoms) of the motion.
%    A top is higher than the point before and after it; a bottom is lower.
k     = (2:N-1)';
isTop = x(k) >= x(k-1) & x(k) > x(k+1);
isBot = x(k) <= x(k-1) & x(k) < x(k+1);
iExt  = k(isTop | isBot);
% The release point is the first turning point (the cart starts at rest
% at its largest displacement), so count the first sample too.
if x(1) ~= x(2)
    iExt = [1; iExt];
end

% 2) Half-swing heights: H(i) = |x(next turning point) - x(this one)|.
%    Stop at the first tiny swing (under 5% of the first): those are
%    dominated by friction, noise and the final resting offset.
H = abs(diff(x(iExt)));
if ~isempty(H)
    nKeep = find(H < 0.05*H(1), 1) - 1;
    if ~isempty(nKeep)
        H = H(1:nKeep);
    end
end
nH = numel(H);
if nH < 2
    out.note = 'Fewer than two half-swings: the response does not oscillate enough, so zeta and wn are not reliably identifiable.';
    return
end
iUsed = iExt(1:nH+1);                 % turning points that the heights use
tUsed = t(iUsed);

% 3) Log decrement.
%    H(i) and H(i+2) are one full cycle apart, so each one-cycle estimate is
%    ln(H(i)/H(i+2)); average them. With only two half-swings, use the
%    half-cycle estimate 2*ln(H(1)/H(2)) instead (less reliable).
if nH >= 3
    out.delta = mean(log(H(1:end-2) ./ H(3:end)));
    out.note  = sprintf('Peak-to-peak half-swings: %d heights, average of %d one-cycle estimates.', nH, nH-2);
else
    out.delta = 2*log(H(1) / H(2));
    out.note  = 'Only two half-swings: half-cycle estimate 2*ln(H1/H2), less reliable.';
end
out.note = [out.note ' With dry friction, delta changes with amplitude, so this is an average.'];

% 4) Damped period = 2 x average half-swing time. Like the Lab 1 report,
%    leave out the release half-swing when there are others to use.
hs = diff(tUsed);
if numel(hs) >= 2
    hs = hs(2:end);
end
out.Td = 2*mean(hs);
out.wd = 2*pi / out.Td;

% 5) Damping ratio and undamped natural frequency.
out.zeta = out.delta / sqrt(4*pi^2 + out.delta^2);
out.wn   = out.wd / sqrt(1 - out.zeta^2);

out.peakTimes  = tUsed;
out.peakValues = x(iUsed);
out.valid = true;
