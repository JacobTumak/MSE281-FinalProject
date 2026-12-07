function dvf = rcFilterDeriv(t, vf, p, vin)
%RCFILTERDERIV  Virtual first-order RC low-pass filter.
%   Checkpoint 4 (outline section 8.3):
%       R*C*vf' + vf = vin(t),     wc = 1/(R*C)
%   (A virtual analog block applied to the accelerometer signal.)
%
%   Inputs:  t    time [s]
%            vf   filter output (state), scalar
%            p    parameter struct: p.R [ohm], p.C [F]
%            vin  function handle: vin(t) = filter input
%   Output:  dvf  derivative of vf (scalar)
%
%   Check:   checks/check_rcFilterDeriv.m

% RC low-pass filter: R*C*vf' + vf = vin(t), solved for vf':
%   vf' = (vin(t) - vf) / (R*C)
% The output vf "chases" the input: the bigger the gap, the faster it moves.
% R*C is the time constant tau [s].
dvf = (vin(t) - vf) / (p.R * p.C);
end
