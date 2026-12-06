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

% TODO(team): delete the next line and implement the method.
notImplemented(mfilename);
end
