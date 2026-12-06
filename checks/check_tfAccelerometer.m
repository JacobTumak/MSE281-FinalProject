function check_tfAccelerometer()
%CHECK_TFACCELEROMETER  A_hat/X'' = wa^2/(s^2 + 2 za wa s + wa^2), wa = 100, za = 0.3.
p = testParams();
w = [10 100 300];
[num, den] = tfAccelerometer(p);
assertClose(polyResponse(num, den, w), 1e4 ./ (-w.^2 + 60j*w + 1e4), 1e-9, 'A_hat/X''''');
end
