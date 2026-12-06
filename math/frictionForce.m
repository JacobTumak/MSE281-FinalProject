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

% TODO(team): delete the next line and write the friction law.
notImplemented(mfilename);
end
