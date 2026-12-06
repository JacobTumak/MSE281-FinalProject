function p = defaultParams()
%DEFAULTPARAMS  Default parameter struct for the OSCAR digital twin (SI units).
%
%   Measured values come from our own Lab 1 run D1 (medium springs, 1.2 kg
%   added mass, released from 40.9 mm). Anything we did not measure is marked
%   ASSUMED; change it in the GUI or here, and say so in the report.
%
%   See framework/paramSpec.m for labels, display units and notes.

% --- Cart (Checkpoint 1) -------------------------------------------------
p.m   = 1.2816;   % [kg]     total moving mass: 1.2 kg added + 0.0816 kg cart (Lab 1)
p.k0  = 702;      % [N/m]    frame springs, from Lab 1 D1 period
p.c0  = 7.32;     % [N*s/m]  equivalent viscous damping, Lab 1 D1 log decrement

% --- Motor/cable coupling (Checkpoint 2) ---------------------------------
p.kc  = 800;      % [N/m]    ASSUMED cable/coupling stiffness (not measured)
p.engaged = false;    % motor/cable engaged?

% --- Simplified DC motor (Checkpoint 2) ----------------------------------
p.tauM = 0.05;    % [s]      ASSUMED motor speed time constant
p.Km   = 20;      % [rad/s per unit command] ASSUMED steady-state speed gain
p.rM   = 0.006;   % [m]      ASSUMED pulley radius, y_m = rM * theta
p.motorDrive = false; % drive y_m(t) from the motor model instead of prescribing it

% --- Friction (Checkpoint 4) ---------------------------------------------
p.frictionOn = false;
p.cf   = 5;       % [N*s/m]  extra equivalent-viscous friction when ON
p.Fc   = 0;       % [N]      optional smooth Coulomb friction level when ON
p.vEps = 0.005;   % [m/s]    Coulomb smoothing velocity: Fc*tanh(v/vEps)

% --- Virtual accelerometer (Checkpoint 4) ---------------------------------
p.wa  = 800;      % [rad/s]  sensor natural frequency (simulated, not MPU-6050 internals)
p.za  = 0.7;      % [-]      sensor damping ratio

% --- Virtual RC filter (Checkpoint 4) -------------------------------------
p.R   = 10e3;     % [ohm]
p.C   = 1e-6;     % [F]      -> fc = 1/(2*pi*R*C) = 15.9 Hz
end
