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

% Damping: add friction's equivalent viscous term only if friction is ON
c = p.c0;
if p.frictionOn
    c = p.c0 + p.cf;
end

switch lower(inputType)
    case 'force'    % X(s)/F(s), motor/cable disengaged
        num = 1;
        den = [p.m, c, p.k0];
    case 'motor'    % X(s)/Ym(s), engaged
        num = p.kc;
        den = [p.m, c, p.k0 + p.kc];
    otherwise
        error('tfCart:badInput', 'inputType must be ''force'' or ''motor''.');
end
end
