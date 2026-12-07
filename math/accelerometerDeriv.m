function ds = accelerometerDeriv(t, s, p, a)
%ACCELEROMETERDERIV  Virtual second-order accelerometer (proof mass).
%   Checkpoint 4 (outline section 8.2). z = proof-mass displacement relative
%   to the cart:
%       z'' + 2*za*wa*z' + wa^2*z = -x''(t)
%   The framework computes the calibrated sensor output a_hat = -wa^2 * z.
%
%   States:  s(1) = z  [m]     s(2) = z'  [m/s]
%   Inputs:  t   time [s]
%            s   2x1 state vector
%            p   parameter struct: p.wa, p.za
%            a   function handle: a(t) = TRUE cart acceleration x'' [m/s^2]
%   Output:  ds  2x1 COLUMN vector [z'; z'']
%
%   Check:   checks/check_accelerometerDeriv.m

z  = s(1);     % proof-mass displacement relative to the cart [m]
zd = s(2);     % proof-mass velocity relative to the cart     [m/s]

% Sensor equation, solved for z'':
%   z'' = -2*za*wa*z' - wa^2*z - x''(t)
% The proof mass is a tiny mass-spring-damper inside the sensor; the cart's
% acceleration x'' pushes it the opposite way (that is the -x'' term).
zdd = -2*p.za*p.wa*zd - p.wa^2*z - a(t);

% Same two-state idea as the cart: [z'; z''].
ds = [zd; zdd];
end
