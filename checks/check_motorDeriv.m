function check_motorDeriv()
%CHECK_MOTORDERIV  tauM = 0.1, Km = 10.
p = testParams();
% theta = 1, omega = 3, u = 0.5:  omega' = (10*0.5 - 3)/0.1 = 20, theta' = 3
ds = motorDeriv(0, [1; 3], p, @(t) 0.5);
assertTrue(isequal(size(ds), [2 1]), 'motorDeriv must return a 2x1 column vector.');
assertClose(ds, [3; 20], 1e-9, '[theta''; omega'']');
% Step u = 1 from rest: omega(t) = Km*(1 - exp(-t/tauM)) -> omega(0.1) = 10*(1 - e^-1)
[~, S] = ode45(@(t, s) motorDeriv(t, s, p, @(t) 1), [0 0.05 0.1], [0; 0], odeOpts());
assertClose(S(end, 2), 10*(1 - exp(-1)), 1e-5, 'omega(tauM) after a unit step');
end
