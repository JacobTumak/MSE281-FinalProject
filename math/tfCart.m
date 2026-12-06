function [num, den] = tfCart(p, inputType)
%TFCART  Cart transfer function as polynomial coefficients in s.
%   Checkpoint 3 (outline section 7.1). Laplace transform of the cart
%   equation with zero initial conditions. Use c = c0 + cf when
%   p.frictionOn is true (equivalent viscous friction), else c = c0.
%
%   inputType = 'force':  X(s)/F(s)   (motor/cable disengaged, force input)
%   inputType = 'motor':  X(s)/Ym(s)  (engaged, motor-side displacement input)
%
%   Output: num, den  row vectors of polynomial coefficients, highest power
%           first, e.g. den = [m c k] means m*s^2 + c*s + k.
%
%   Check:   checks/check_tfCart.m

% TODO(team): delete the next line and return num/den for both cases.
notImplemented(mfilename);
end
