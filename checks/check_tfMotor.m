function check_tfMotor()
%CHECK_TFMOTOR  Ym/U = rM*Km / (s*(tauM*s + 1)), with rM*Km = 0.1, tauM = 0.1.
p = testParams();
w = [0.5 10 100];
[num, den] = tfMotor(p);
assertClose(polyResponse(num, den, w), 0.1 ./ (1j*w .* (0.1j*w + 1)), 1e-9, 'Ym/U');
end
