function check_rcFilterDeriv()
%CHECK_RCFILTERDERIV  R = 500 ohm, C = 1 mF -> RC = 0.5 s.
p = testParams();
% vf = 0.3, vin = 1:  vf' = (1 - 0.3)/0.5 = 1.4
assertClose(rcFilterDeriv(0, 0.3, p, @(t) 1), 1.4, 1e-9, 'vf'' at vf=0.3, vin=1');
% Unit step from 0: vf(RC) = 1 - exp(-1)
[~, V] = ode45(@(t, v) rcFilterDeriv(t, v, p, @(t) 1), [0 0.25 0.5], 0, odeOpts());
assertClose(V(end), 1 - exp(-1), 1e-6, 'vf(t = RC) after a unit step');
end
