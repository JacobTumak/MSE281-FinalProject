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

% TODO(team): delete the next line and implement your rule.
notImplemented(mfilename);
end
