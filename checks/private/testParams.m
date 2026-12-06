function p = testParams()
%TESTPARAMS  Simple round numbers used by the checks (NOT the lab values).
p = defaultParams();
p.m = 2; p.c0 = 4; p.k0 = 50; p.kc = 30;
p.frictionOn = false; p.cf = 1; p.Fc = 0.5; p.vEps = 0.01;
p.tauM = 0.1; p.Km = 10; p.rM = 0.01;
p.wa = 100; p.za = 0.3;          % 2*za*wa = 60 (not equal to wa)
p.R = 500; p.C = 1e-3;          % RC = 0.5 s (not 1, so swapped terms are caught)
end
