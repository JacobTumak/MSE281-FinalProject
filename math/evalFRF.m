function H = evalFRF(num, den, w)
%EVALFRF  Evaluate a transfer function on the imaginary axis, s = j*w.
%   Checkpoint 3 (outline section 7.1).
%
%   Inputs:  num, den  polynomial coefficients (highest power first)
%            w         vector of frequencies [rad/s]
%   Output:  H         complex frequency response, same size as w.
%                      |H| = abs(H), phase = angle(H).
%   Hint: polyval evaluates a polynomial at any (complex) value.
%
%   Check:   checks/check_evalFRF.m

% H(jw) = num(jw) / den(jw), evaluated at each frequency in w [rad/s]
s = 1j * w;
H = polyval(num, s) ./ polyval(den, s);

end
