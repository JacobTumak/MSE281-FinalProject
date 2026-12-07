function ds = motorDeriv(t, s, p, u)
%MOTORDERIV  Simplified DC motor: first-order speed, angle by integration.
%   Checkpoint 2 (outline section 6, "separate simplified DC motor module").
%
%   Speed model:     tauM * omega' + omega = Km * u(t)
%   Angle:           theta' = omega
%   (The framework converts angle to cable displacement: y_m = rM * theta.)
%   NOTE: this is NOT a position servo; a constant command keeps it turning.
%
%   States:  s(1) = theta  motor angle [rad]
%            s(2) = omega  motor speed [rad/s]
%   Inputs:  t   time [s]
%            s   2x1 state vector
%            p   parameter struct: p.tauM, p.Km
%            u   function handle: u(t) = motor command [normalized, unitless]
%   Output:  ds  2x1 COLUMN vector [theta'; omega']
%
%   Check:   checks/check_motorDeriv.m

omega = s(2);                                   % motor speed [rad/s]

dtheta = omega;                                 % angle is the integral of speed
domega = (p.Km*u(t) - omega) / p.tauM;          % first-order speed dynamics

ds = [dtheta; domega];                          % column vector
end
