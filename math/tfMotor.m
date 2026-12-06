function [num, den] = tfMotor(p)
%TFMOTOR  Motor transfer function Ym(s)/U(s) (command to cable displacement).
%   Checkpoint 2/3. From motorDeriv: tauM*omega' + omega = Km*u,
%   theta' = omega, y_m = rM*theta.
%
%   Output: num, den  row vectors, highest power of s first.
%
%   Check:   checks/check_tfMotor.m

% Motor speed (first order) -> angle (integrator) -> cable displacement
%   Ym(s)/U(s) = rM*Km / ( s*(tauM*s + 1) )
num = p.rM * p.Km;
den = [p.tauM, 1, 0];     % tauM*s^2 + s, so there is a pole at s = 0

end
