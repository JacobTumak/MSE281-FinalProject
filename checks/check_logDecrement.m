function check_logDecrement()
%CHECK_LOGDECREMENT  Synthetic free responses with known zeta and wn.
zeta = 0.1; wn = 20; wd = wn*sqrt(1 - zeta^2);
t = (0:0.001:5)';                  % long enough to settle at the end
x = 0.04 * exp(-zeta*wn*t) .* cos(wd*t);
out = logDecrement(t, x);
assertFields(out, {'Td','wd','delta','zeta','wn','peakTimes','peakValues','valid','note'}, 'logDecrement');
assertTrue(out.valid, 'a clearly oscillating response should be valid');
assertClose(out.Td,    2*pi/wd,                         0.02, 'Td');
assertClose(out.delta, 2*pi*zeta/sqrt(1 - zeta^2),     0.05, 'delta');
assertClose(out.zeta,  zeta,                            0.05, 'zeta');
assertClose(out.wn,    wn,                              0.02, 'wn');

% The cart rarely stops exactly at zero (Lab 1: -2.8 to +10.4 mm).
% Measure about the final value: a 3 mm offset should not change zeta much.
out = logDecrement(t, x + 0.003);
assertClose(out.zeta, zeta, 0.05, 'zeta with a 3 mm resting offset');

% No oscillation -> not identifiable.
out = logDecrement(t, 0.04*exp(-5*t));
assertTrue(~out.valid, 'a decaying exponential has no peaks: valid must be false');
end
