function check_cartDisengagedDeriv()
%CHECK_CARTDISENGAGEDDERIV  One hand-calculated point, then a full free response.
p = testParams();     % m = 2, c0 = 4, k0 = 50, friction OFF

% 1) One evaluation: x = 0.01 m, v = 0.2 m/s, F = 4 N
%    x'' = (4 - 4*0.2 - 50*0.01)/2 = 1.35
ds = cartDisengagedDeriv(0, [0.01; 0.2], p, @(t) 4);
assertTrue(isequal(size(ds), [2 1]), 'cartDisengagedDeriv must return a 2x1 column vector.');
assertClose(ds, [0.2; 1.35], 1e-9, '[x''; x''''] at x=0.01, v=0.2, F=4');

% 2) Free response vs the closed-form underdamped solution
%    zeta = 0.2, wn = 5, x0 = 20 mm, v0 = 0
x0 = 0.02; zeta = 0.2; wn = 5; wd = wn*sqrt(1 - zeta^2);
tq = [0.3 1 2];
xExact = exp(-zeta*wn*tq) .* (x0*cos(wd*tq) + zeta*wn*x0/wd*sin(wd*tq));
[~, S] = ode45(@(t, s) cartDisengagedDeriv(t, s, p, @(t) 0), [0 tq], [x0; 0], odeOpts());
assertClose(S(2:end, 1), xExact, 1e-4, 'ode45 free response vs closed form', 1e-7);

% 3) Friction ON (uses your frictionForce): x = 0, v = 0.2, F = 0
%    Ff = cf*v + Fc*tanh(v/vEps) = 0.2 + 0.5*tanh(20);  x'' = (-4*0.2 - Ff)/2
p.frictionOn = true;
ds = cartDisengagedDeriv(0, [0; 0.2], p, @(t) 0);
assertClose(ds(2), (-0.8 - (0.2 + 0.5*tanh(20)))/2, 1e-9, 'x'''' with friction ON');
end
