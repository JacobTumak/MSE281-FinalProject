function spec = paramSpec()
%PARAMSPEC  How each numeric parameter is shown in the GUI table.
%   Columns: field, label, display units, scale (display = SI * scale), note.
spec = {
  'm',    'Mass m',                'kg',      1,    'Lab 1 D1'
  'k0',   'Frame springs k0',      'N/m',     1,    'Lab 1 D1'
  'c0',   'Damping c0',            'N*s/m',   1,    'Lab 1 D1'
  'kc',   'Cable coupling kc',     'N/m',     1,    'ASSUMED'
  'cf',   'Friction viscous cf',   'N*s/m',   1,    'ASSUMED'
  'Fc',   'Friction Coulomb Fc',   'N',       1,    'ASSUMED'
  'vEps', 'Coulomb v_eps',         'mm/s',    1e3,  'smoothing'
  'tauM', 'Motor tau_m',           's',       1,    'ASSUMED'
  'Km',   'Motor gain Km',         'rad/s/u', 1,    'ASSUMED'
  'rM',   'Pulley radius r',       'mm',      1e3,  'ASSUMED'
  'wa',   'Accel. w_a',            'rad/s',   1,    'sensor'
  'za',   'Accel. zeta_a',         '-',       1,    'sensor'
  'R',    'RC filter R',           'kOhm',    1e-3, 'virtual'
  'C',    'RC filter C',           'uF',      1e6,  'virtual'
};
end
