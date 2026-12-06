function check_tfCart()
%CHECK_TFCART  Compare H(jw) with the hand-derived transfer functions.
p = testParams();               % m = 2, c0 = 4, k0 = 50, kc = 30
w = [1 5 20];
[num, den] = tfCart(p, 'force');
assertTrue(isnumeric(num) && isnumeric(den), 'tfCart must return numeric num and den.');
assertClose(polyResponse(num, den, w), 1 ./ (-2*w.^2 + 4j*w + 50), 1e-9, 'X/F = 1/(m s^2 + c s + k0)');
[num, den] = tfCart(p, 'motor');
assertClose(polyResponse(num, den, w), 30 ./ (-2*w.^2 + 4j*w + 80), 1e-9, 'X/Ym = kc/(m s^2 + c s + k0 + kc)');
p.frictionOn = true;            % c = c0 + cf = 5
[num, den] = tfCart(p, 'force');
assertClose(polyResponse(num, den, w), 1 ./ (-2*w.^2 + 5j*w + 50), 1e-9, 'X/F with friction ON');
end
