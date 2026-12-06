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

% TODO(team): delete the next line and implement the method.
notImplemented(mfilename);
end
