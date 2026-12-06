function out = pointwiseEstimate(w, H)
%POINTWISEESTIMATE  Estimate wn and zeta from ONE point of a normalized FRF.
%   Checkpoint 3 (outline section 7.3). Valid only for the ideal normalized
%   second-order low-pass prototype H = 1/(1 - r^2 + j*2*zeta*r), r = w/wn.
%
%     M = |H|,  phi = angle(H)
%     a = cos(phi)/M,   b = -sin(phi)/M
%     wn_est   = w / sqrt(1 - a)
%     zeta_est = b / (2*sqrt(1 - a))
%   Require 1 - a > 0; otherwise the point is invalid (return NaN estimates).
%
%   Inputs:  w  frequency of the point [rad/s] (scalar)
%            H  complex normalized response at w (scalar)
%   Output:  out struct with fields .wnEst, .zetaEst, .a, .b, .valid
%
%   Check:   checks/check_pointwiseEstimate.m

% TODO(team): delete the next line and implement the estimate.
notImplemented(mfilename);
end
