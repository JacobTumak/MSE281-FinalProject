function check_pointwiseEstimate()
%CHECK_POINTWISEESTIMATE  Ideal prototype with zeta = 0.2, wn = 10 must give exact estimates.
zeta = 0.2; wn = 10;
for w = [3 10 25]
    r = w/wn;
    H = 1 / (1 - r^2 + 2j*zeta*r);
    out = pointwiseEstimate(w, H);
    assertFields(out, {'wnEst','zetaEst','a','b','valid'}, 'pointwiseEstimate');
    assertTrue(out.valid, sprintf('point at w = %g should be valid', w));
    assertClose(out.wnEst,   wn,   1e-9, sprintf('wnEst at w = %g', w));
    assertClose(out.zetaEst, zeta, 1e-9, sprintf('zetaEst at w = %g', w));
    assertClose(out.a, 1 - r^2,    1e-9, sprintf('a at w = %g', w), 1e-12);
end
% A point that does not fit the prototype (1 - a <= 0) must be flagged.
out = pointwiseEstimate(1, 0.5);          % a = 2
assertTrue(~out.valid, 'H = 0.5 gives 1 - a < 0, so valid must be false');
assertTrue(isnan(out.wnEst) && isnan(out.zetaEst), 'invalid points must return NaN estimates');
end
