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

% TODO(team): delete the next line and write the filter equation.
notImplemented(mfilename);
end
