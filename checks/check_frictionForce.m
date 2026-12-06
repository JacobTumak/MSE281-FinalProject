function check_frictionForce()
%CHECK_FRICTIONFORCE  cf = 1, Fc = 0.5, vEps = 0.01.
p = testParams();
v = [-0.2 0 0.2];
Ff = frictionForce(v, p);                 % friction OFF
assertTrue(isequal(size(Ff), size(v)), 'frictionForce must return the same size as v.');
assertClose(Ff, [0 0 0], 0, 'friction OFF gives zero force', 0);
p.frictionOn = true;
assertClose(frictionForce(v, p), v + 0.5*tanh(v/0.01), 1e-9, 'cf*v + Fc*tanh(v/vEps)');
assertClose(frictionForce(0.2, p), -frictionForce(-0.2, p), 1e-12, 'friction is odd in v');
end
