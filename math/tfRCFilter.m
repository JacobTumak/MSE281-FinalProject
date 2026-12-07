function [num, den] = tfRCFilter(p)
%TFRCFILTER  RC filter transfer function Vf(s)/Vin(s).
%   Checkpoint 4. From R*C*vf' + vf = vin.
%   Output: num, den  row vectors, highest power of s first.
%
%   Check:   checks/check_tfRCFilter.m

% Laplace transform with zero initial conditions:
%   R*C*s*Vf(s) + Vf(s) = Vin(s)   ->   Vf(s)/Vin(s) = 1 / (R*C*s + 1)
% One pole at s = -1/(R*C): a first-order low-pass with cutoff wc = 1/(R*C).
num = 1;
den = [p.R*p.C, 1];
end
