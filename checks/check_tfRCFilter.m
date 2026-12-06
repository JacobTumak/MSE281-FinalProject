function check_tfRCFilter()
%CHECK_TFRCFILTER  Vf/Vin = 1/(RC s + 1), RC = 0.5 s.
p = testParams();
w = [0.1 1 10];
[num, den] = tfRCFilter(p);
assertClose(polyResponse(num, den, w), 1 ./ (0.5j*w + 1), 1e-9, 'Vf/Vin');
end
