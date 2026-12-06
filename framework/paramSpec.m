function spec = paramSpec()
%PARAMSPEC  How each numeric parameter is shown in the GUI table.
%   Columns: field, label, display units, scale (display = SI * scale), note.
spec = {
  'm',    'Mass m',                    'kg',          1,    'Lab 1 run D1'
  'k0',   'Frame springs k0',          'N/m',         1,    'Lab 1 run D1'
  'c0',   'Damping c0',                'N*s/m',       1,    'Lab 1 D1 log decrement'
  'kc',   'Cable coupling kc',         'N/m',         1,    'ASSUMED'
  'cf',   'Friction: viscous cf',      'N*s/m',       1,    'used when friction ON'
  'Fc',   'Friction: Coulomb Fc',      'N',           1,    'optional; when ON'
  'vEps', 'Coulomb smoothing v_eps',   'mm/s',        1e3,  'tanh(v/v_eps)'
  'tauM', 'Motor time const tau_m',    's',           1,    'ASSUMED'
  'Km',   'Motor speed gain Km',       'rad/s per u', 1,    'ASSUMED'
  'rM',   'Pulley radius r',           'mm',          1e3,  'ASSUMED'
  'wa',   'Accel. nat. freq w_a',      'rad/s',       1,    'sensor model'
  'za',   'Accel. damping zeta_a',     '-',           1,    'sensor model'
  'R',    'RC filter R',               'kOhm',        1e-3, 'virtual analog'
  'C',    'RC filter C',               'uF',          1e6,  'virtual analog'
};
end
