function Ff = frictionForce(v, p)
%FRICTIONFORCE  Friction force opposing the cart velocity.
%   Checkpoint 4 (outline section 8.1). Required: amplitude-averaged
%   equivalent viscous friction. Optional: smooth Coulomb approximation.
%
%     If p.frictionOn is false:  Ff = 0
%     Otherwise:                 Ff = cf*v + Fc*tanh(v / vEps)
%
%   Ff is the force that OPPOSES motion; the cart equations subtract it.
%
%   Inputs:  v  cart velocity [m/s] (scalar or vector)
%            p  parameter struct: p.frictionOn, p.cf, p.Fc, p.vEps
%   Output:  Ff friction force [N], same size as v
%
%   Check:   checks/check_frictionForce.m

% Friction switched off: no force, same size as v.
if ~p.frictionOn
    Ff = zeros(size(v));
    return
end

% Friction switched on: two parts, both pointing against the motion.
%   cf*v              equivalent viscous friction (the required model):
%                     grows with speed, like an extra damper.
%   Fc*tanh(v/vEps)   smooth Coulomb (dry) friction (optional extension):
%                     about +Fc when moving right, -Fc when moving left.
%                     tanh is a smooth version of sign(v), so ode45 does not
%                     have to deal with a sudden jump at v = 0.
% The .* and ./ work element by element, so v can be a whole vector.
Ff = p.cf .* v + p.Fc .* tanh(v ./ p.vEps);
end
