function check_naturalParams()
%CHECK_NATURALPARAMS  Hand-calculated values for m = 2, k0 = 50, kc = 30, c0 = 4.
p = testParams();
out = naturalParams(p);
assertFields(out, {'wn0','zeta0','wn1','zeta1'}, 'naturalParams');
assertClose(out.wn0,   5,                   1e-9, 'wn0 = sqrt(50/2)');
assertClose(out.zeta0, 0.2,                 1e-9, 'zeta0 = 4/(2*sqrt(2*50))');
assertClose(out.wn1,   sqrt(40),            1e-9, 'wn1 = sqrt((50+30)/2)');
assertClose(out.zeta1, 4/(2*sqrt(160)),     1e-9, 'zeta1 = 4/(2*sqrt(2*80))');
% Friction ON adds cf = 1 to the equivalent viscous damping.
p.frictionOn = true;
out = naturalParams(p);
assertClose(out.zeta0, 0.25,                1e-9, 'zeta0 with friction ON (c = c0 + cf = 5)');
end
