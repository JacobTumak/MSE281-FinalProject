function ds = cartEngagedDeriv(t, s, p, ym)
%CARTENGAGEDDERIV  State derivative of the cart, motor/cable ENGAGED.
%   Checkpoint 2 (outline section 6): compliant coupling, prescribed y_m(t).
%
%   Equation of motion:
%       m*x'' + c0*x' + (k0 + kc)*x = kc*y_m(t) - Ff
%   Ff = frictionForce(x', p) only when p.frictionOn is true.
%   No cable damping in the required model.
%
%   States:  s(1) = x    [m]     s(2) = x'  [m/s]
%   Inputs:  t   time [s]
%            s   2x1 state vector
%            p   parameter struct: p.m, p.c0, p.k0, p.kc, p.frictionOn
%            ym  function handle: ym(t) = motor-side displacement [m]
%   Output:  ds  2x1 COLUMN vector [x'; x'']
%
%   Check:   checks/check_cartEngagedDeriv.m

% TODO(team): delete the next line and write the state equations.
notImplemented(mfilename);
end
