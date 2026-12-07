function out = likelyOrder(w, H)
%LIKELYORDER  Hypothesis for model order from magnitude slope and phase trend.
%   Checkpoint 3 (outline section 7.2). Low-pass rules of thumb:
%     high-frequency magnitude slope ~ -20*n dB/decade
%     phase heads toward -90*n degrees
%   This is a hypothesis, not proof: zeros, integrators, friction and
%   measurement limits also change phase. Say so in .reason.
%
%   Inputs:  w  frequency vector [rad/s] (increasing)
%            H  complex response at those frequencies
%   Output:  out struct with fields
%              .order   integer best guess
%              .slope   high-frequency magnitude slope [dB/decade]
%              .phaseEnd  phase at the highest frequency [deg] (unwrapped)
%              .reason  one-line explanation for the GUI
%
%   Check:   checks/check_likelyOrder.m

w = w(:);  H = H(:);
if any(abs(H) == 0)
    error('likelyOrder:zeroH', 'H cannot be 0 at any frequency.');
end


% Magnitude in dB and unwrapped phase in degrees
magDB = 20*log10(abs(H));
phase = unwrap(angle(H)) * 180/pi;

% High-frequency slope: straight-line fit of dB vs log10(w) over the top third of points
n   = numel(w);
k   = max(2, ceil(n/3));
idx = (n-k+1):n;
pf  = polyfit(log10(w(idx)), magDB(idx), 1);

out.slope    = pf(1);          % dB/decade
out.phaseEnd = phase(end);     % deg at the highest frequency

% Rules of thumb: slope ~ -20*n dB/decade, phase -> -90*n deg
nSlope = max(1, round(-out.slope/20));
nPhase = max(1, round(-out.phaseEnd/90));
out.order = round((nSlope + nPhase)/2);

out.reason = sprintf(['Slope %.0f dB/dec suggests order %d, phase %.0f deg suggests order %d. ' ...
    'Hypothesis only: zeros, integrators, friction and limited bandwidth also change phase.'], ...
    out.slope, nSlope, out.phaseEnd, nPhase);

end
