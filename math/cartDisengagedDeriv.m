function ds = cartDisengagedDeriv(t, s, p, F)
%CARTDISENGAGEDDERIV  State derivative of the cart, motor/cable DISENGAGED.
%   Checkpoint 1 (free response) and the force-input case of Checkpoint 3.
%
%   Equation of motion (from the free-body diagram, +x to the right):
%       m*x'' + c0*x' + k0*x = F(t) - Ff
%   Ff is the friction force from frictionForce(x', p); it is only present
%   when p.frictionOn is true (otherwise Ff = 0).
%
%   States:  s(1) = x    cart displacement from equilibrium [m]
%            s(2) = x'   cart velocity [m/s]
%
%   Inputs:  t   time [s]
%            s   2x1 state vector
%            p   parameter struct: p.m, p.c0, p.k0, p.frictionOn (+ friction params)
%            F   function handle: F(t) = applied force [N]. For a free response
%                the framework passes F = @(t) 0.
%   Output:  ds  2x1 COLUMN vector [x'; x'']
%
%   ode45 calls this many times; the framework does the integration in
%   framework/runTwin.m so you only write the physics here.
%
%   Check:   checks/check_cartDisengagedDeriv.m

x = s(1);     % displacement [m]
v = s(2);     % velocity     [m/s]

% Friction force (opposes motion). Zero unless friction is switched on.
Ff = 0;
if p.frictionOn
    Ff = frictionForce(v, p);
end

% Newton's 2nd law from the FBD, solved for acceleration:
%   m*x'' = F(t) - c0*x' - k0*x - Ff
a = (F(t) - p.c0*v - p.k0*x - Ff) / p.m;

% First state equation: x1' = x2.  Second: x2' = a.
ds = [v; a];
end
