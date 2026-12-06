function check_stepMetrics()
%CHECK_STEPMETRICS  Underdamped (applicable) and overdamped (not applicable) steps.
t = (0:0.001:4)';  tStep = 0.5;  x0 = 0.001;  A = 0.02;  wn = 10;
tau = max(t - tStep, 0);

% Underdamped, zeta = 0.3
zeta = 0.3; wd = wn*sqrt(1 - zeta^2);
y = A * (1 - exp(-zeta*wn*tau)/sqrt(1 - zeta^2) .* sin(wd*tau + acos(zeta)));
out = stepMetrics(t, x0 + y, tStep);
assertFields(out, {'x0','xFinal','PO','tPeak','Td','zeta','wn','applicable','note'}, 'stepMetrics');
assertTrue(out.applicable, 'an underdamped step should be applicable');
assertClose(out.x0,     x0,                                   0.01, 'x0');
assertClose(out.xFinal, x0 + A,                               0.01, 'xFinal');
assertClose(out.PO,     100*exp(-zeta*pi/sqrt(1 - zeta^2)),   0.02, 'PO [%]');
assertClose(out.tPeak,  tStep + pi/wd,                        0.01, 'tPeak');
assertClose(out.Td,     2*pi/wd,                              0.02, 'Td');
assertClose(out.zeta,   zeta,                                 0.02, 'zeta');
assertClose(out.wn,     wn,                                   0.02, 'wn');

% Overdamped, zeta = 2: monotonic, so the overshoot formulas do not apply.
zeta = 2;
s1 = -wn*(zeta - sqrt(zeta^2 - 1));  s2 = -wn*(zeta + sqrt(zeta^2 - 1));
y = A * (1 - (s2*exp(s1*tau) - s1*exp(s2*tau)) / (s2 - s1));
out = stepMetrics(t, x0 + y, tStep);
assertTrue(~out.applicable, 'an overdamped (monotonic) step must have applicable = false');
assertTrue(isnan(out.zeta) && isnan(out.wn), 'not-applicable steps must return NaN zeta and wn');
end
