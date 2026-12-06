function check_cartEngagedDeriv()
%CHECK_CARTENGAGEDDERIV  Hand-calculated points for m = 2, c0 = 4, k0 = 50, kc = 30.
p = testParams();

% 1) x = 0.01, v = 0.2, ym(t) = 0.01*t evaluated at t = 2 -> ym = 0.02
%    x'' = (30*0.02 - 4*0.2 - 80*0.01)/2 = -0.5
ds = cartEngagedDeriv(2, [0.01; 0.2], p, @(t) 0.01*t);
assertTrue(isequal(size(ds), [2 1]), 'cartEngagedDeriv must return a 2x1 column vector.');
assertClose(ds, [0.2; -0.5], 1e-9, '[x''; x''''] at t=2, x=0.01, v=0.2');

% 2) Static equilibrium for a constant ym = 0.02: x = kc*ym/(k0+kc) = 0.0075
ds = cartEngagedDeriv(0, [0.0075; 0], p, @(t) 0.02);
assertClose(ds, [0; 0], 0, 'derivative at static equilibrium', 1e-12);
end
