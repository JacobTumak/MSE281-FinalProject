function [num, den] = tfAccelerometer(p)
%TFACCELEROMETER  Sensor transfer function A_hat(s)/X''(s).
%   Checkpoint 4. From z'' + 2*za*wa*z' + wa^2*z = -x'' and a_hat = -wa^2*z.
%   Output: num, den  row vectors, highest power of s first.
%
%   Check:   checks/check_tfAccelerometer.m

% Laplace transform with zero initial conditions:
%   (s^2 + 2*za*wa*s + wa^2) Z(s) = -s^2 X(s) = -A(s)     (A = true acceleration)
%   A_hat(s) = -wa^2 Z(s)
% so A_hat(s)/A(s) = wa^2 / (s^2 + 2*za*wa*s + wa^2).
% It reads 1 at low frequency (a calibrated sensor) and rolls off above wa.
num = p.wa^2;
den = [1, 2*p.za*p.wa, p.wa^2];
end
