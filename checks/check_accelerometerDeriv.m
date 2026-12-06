function check_accelerometerDeriv()
%CHECK_ACCELEROMETERDERIV  wa = 100 rad/s, za = 0.3.
p = testParams();
% z = 0.001, z' = 0.02, a = 2:  z'' = -2*0.3*100*0.02 - 100^2*0.001 - 2 = -13.2
ds = accelerometerDeriv(0, [0.001; 0.02], p, @(t) 2);
assertTrue(isequal(size(ds), [2 1]), 'accelerometerDeriv must return a 2x1 column vector.');
assertClose(ds, [0.02; -13.2], 1e-9, '[z''; z'''']');
% Constant true acceleration of 2 m/s^2: the calibrated output -wa^2*z settles to 2
[~, S] = ode45(@(t, s) accelerometerDeriv(t, s, p, @(t) 2), [0 0.3], [0; 0], odeOpts());
assertClose(-p.wa^2 * S(end, 1), 2, 1e-3, 'steady-state sensor output for constant a = 2');
end
