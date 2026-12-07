function lab1_overlay(savePng)
%LAB1_OVERLAY  Checkpoint 1: Lab 1 measured peaks vs the simulated free response.
%   lab1_overlay          draws the figure
%   lab1_overlay(true)    also saves it as analysis/lab1_overlay.png
%
%   Outline section 5: "Overlay experimental displacement on the simulated free
%   response. Explain discrepancies and adjust an equivalent viscous damping
%   approximation if appropriate."
%
%   Three panels, friction OFF in the model (pure equivalent viscous damping):
%     1. D1 (40.9 mm release) with c from D1        -> the model's default c0
%     2. D2 (21.8 mm release) with the same c       -> real cart dies out faster
%     3. D2 with c from D2's own log decrement      -> needs more damping
%   Each c comes from our own Lab 1 peaks: logDecrement gives zeta, then
%   c = 2*zeta*sqrt(m*k0). Nothing is fitted or typed in by hand.
%   If one c fitted both runs, the losses would be viscous. They don't, which
%   points to dry (Coulomb) friction: its effect is bigger at small amplitude.

if nargin < 1, savePng = false; end
here = fileparts(mfilename('fullpath'));
root = fileparts(here);
addpath(fullfile(root, 'math'), fullfile(root, 'framework'));

p = defaultParams();
p.frictionOn = false;

% Our Lab 1 runs (peaks typed in from the Lab 1 report, Tables 6 and 7)
d1 = loadLabData(fullfile(root, 'data', 'lab1_D1_peaks.csv'));
d2 = loadLabData(fullfile(root, 'data', 'lab1_D2_peaks.csv'));

% Equivalent viscous damping from each run: c = 2*zeta*sqrt(m*k0)
o1 = logDecrement(d1.t, d1.x);
o2 = logDecrement(d2.t, d2.x);
c1 = 2*o1.zeta*sqrt(p.m*p.k0);
c2 = 2*o2.zeta*sqrt(p.m*p.k0);
fprintf('D1: zeta = %.3f  ->  c = %.2f N*s/m\n', o1.zeta, c1);
fprintf('D2: zeta = %.3f  ->  c = %.2f N*s/m\n', o2.zeta, c2);

runs = {d1, c1, 'D1', 'c from D1';
        d2, c1, 'D2', 'same c as D1';
        d2, c2, 'D2', 'c from D2'};

fig = figure('Name', 'Lab 1 overlay', 'Position', [100 100 900 850]);
try, theme(fig, 'light'); catch, end   % keep it readable in dark-mode MATLAB
for i = 1:3
    d = runs{i, 1};  c = runs{i, 2};
    pc = p;  pc.c0 = c;
    x0 = d.x(1);  t0 = d.t(1);           % release = first recorded peak, at rest
    [ts, S] = ode45(@(t, s) cartDisengagedDeriv(t, s, pc, @(t) 0), 0:1e-4:1, [x0; 0]);
    zeta = c / (2*sqrt(pc.m*pc.k0));

    subplot(3, 1, i);
    plot(ts, 1000*S(:, 1), 'b-', 'LineWidth', 1.2); hold on;
    plot(d.t - t0, 1000*d.x, 'ro', 'MarkerFaceColor', 'r');
    yline(0, 'k:');
    grid on;  xlim([0 1]);
    xlabel('time since release [s]');  ylabel('x [mm]');
    title(sprintf('Lab 1 %s (release %.1f mm): model with %s, c = %.2f N·s/m (\\zeta = %.3f)', ...
        runs{i, 3}, 1000*x0, runs{i, 4}, c, zeta));
    legend('Digital twin (friction OFF)', sprintf('Measured, %s (last dot = where it stopped)', runs{i, 3}), ...
        'Location', 'northeast');
end

if savePng
    exportgraphics(fig, fullfile(here, 'lab1_overlay.png'), 'Resolution', 150);
end
end
