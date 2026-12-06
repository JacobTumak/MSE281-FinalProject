function check_evalFRF()
%CHECK_EVALFRF  H(s) = 1/(s^2 + 2s + 100):  H(j10) = 1/(j20) = -0.05j,  H(j1) = 1/(99 + 2j).
H = evalFRF(1, [1 2 100], [1 10]);
assertTrue(isequal(size(H), [1 2]), 'evalFRF must return the same size as w.');
assertClose(H, [1/(99 + 2j), -0.05j], 1e-12, 'H(jw)');
end
