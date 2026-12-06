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

% Damping used in the model: the dashpot-like losses c0, plus the
% averaged (equivalent viscous) friction cf when friction is switched on.
c = p.c0;
if p.frictionOn
    c = p.c0 + p.cf;
end

% Disengaged: only the OSCAR springs k0 hold the cart.
out.wn0   = sqrt(p.k0 / p.m);
out.zeta0 = c / (2*sqrt(p.m * p.k0));

% Engaged: the taut cable adds a second spring kc in parallel, so the
% total stiffness is k0 + kc. The mass and damping are the same.
kTotal    = p.k0 + p.kc;
out.wn1   = sqrt(kTotal / p.m);
out.zeta1 = c / (2*sqrt(p.m * kTotal));
end
