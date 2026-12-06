function out = naturalParams(p)
%NATURALPARAMS  Ideal natural frequency and damping ratio from m, c, k.
%   Checkpoint 1 (outline section 5) and Checkpoint 2.
%
%   Disengaged (motor/cable off):  wn0 = sqrt(k0/m),        zeta0 = c/(2*sqrt(m*k0))
%   Engaged    (motor/cable on):   wn1 = sqrt((k0+kc)/m),   zeta1 = c/(2*sqrt(m*(k0+kc)))
%
%   Use the total equivalent viscous damping c = c0 + cf when p.frictionOn
%   is true, otherwise c = c0.
%
%   Input:   p    parameter struct (framework/defaultParams.m): p.m, p.k0, p.kc,
%                 p.c0, p.cf, p.frictionOn
%   Output:  out  struct with fields
%                 .wn0, .zeta0   disengaged  [rad/s], [-]
%                 .wn1, .zeta1   engaged     [rad/s], [-]
%
%   Check:   checks/check_naturalParams.m   (run with: runChecks naturalParams)

% TODO(team): delete the next line and write the four equations.
notImplemented(mfilename);
end
