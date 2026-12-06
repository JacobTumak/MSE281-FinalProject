function check_likelyOrder()
%CHECK_LIKELYORDER  First-, second- and third-order low-pass examples.
w  = logspace(-1, 3, 400);
H1 = 1 ./ (1j*w/5 + 1);
r  = w/5;
H2 = 1 ./ (1 - r.^2 + 0.4j*r);
H3 = H2 ./ (1j*w/20 + 1);
names = {'first-order', 'second-order', 'third-order'};
Hs = {H1, H2, H3};
for n = 1:3
    out = likelyOrder(w, Hs{n});
    assertFields(out, {'order','slope','phaseEnd','reason'}, 'likelyOrder');
    assertTrue(out.order == n, sprintf('%s example: expected order %d, got %g', names{n}, n, out.order));
end
end
