function H = polyResponse(num, den, w)
%POLYRESPONSE  Reference H(jw) for checks (independent of the team's evalFRF).
s = 1j * w;
H = polyval(num, s) ./ polyval(den, s);
end
