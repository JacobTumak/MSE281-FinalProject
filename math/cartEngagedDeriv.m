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

x = s(1);                       % cart displacement [m]
v = s(2);                       % cart velocity [m/s]

Ff = frictionForce(v, p);       % friction force opposing motion [N] (0 if friction off)

% Solve the equation of motion for the acceleration:
%   x'' = ( kc*ym - c0*x' - (k0+kc)*x - Ff ) / m
a = (p.kc*ym(t) - p.c0*v - (p.k0 + p.kc)*x - Ff) / p.m;

ds = [v; a];                    % column vector [x'; x'']
end
