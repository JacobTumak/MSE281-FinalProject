function makeFigures(outDir)
%MAKEFIGURES  Regenerate every figure in the final report from the MATLAB twin.
%
%   makeFigures            writes PNG files to figures/
%   makeFigures(outDir)    writes them somewhere else
%
%   All curves come from the team's functions in math/ integrated by
%   framework/runTwin.m (ode45) with the default parameters
%   (framework/defaultParams.m), so the figures match the GUI and the
%   numbers quoted in the report. Runs in MATLAB and GNU Octave.

root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'framework')); setupPaths();
if nargin < 1, outDir = fullfile(root, 'figures'); end
if ~exist(outDir, 'dir'), mkdir(outDir); end

p  = defaultParams();
pe = p; pe.engaged = true;
D1 = loadLabData(fullfile(root, 'data', 'lab1_D1_peaks.csv'));
D2 = loadLabData(fullfile(root, 'data', 'lab1_D2_peaks.csv'));
n0 = naturalParams(p);
cCrit = p.c0 / n0.zeta0;        % zeta = c/(2 sqrt(mk)) is linear in c, so zeta = 1 at c0/zeta0
blue = [0 0.30 0.80]; orange = [0.85 0.35 0]; purple = [0.50 0 0.60];
grey = [0.45 0.45 0.45]; red = [0.85 0.10 0.10];

fig1_schematic(p, outDir);

% ---- Figure 2: damping regimes with the measured D1 extremes ----------------
f = newFig(6.5, 3.2); hold on;
cs = [p.c0, cCrit, 2*cCrit];
cols = {blue, orange, purple}; names = {};
for k = 1:3
    q = p; q.c0 = cs(k);
    r = runTwin(q, freeIn(D1.x(1), 1.5), 'cart');
    plot(r.t, 1000*r.sig.x, 'Color', cols{k}, 'LineWidth', 1.4);
    nk = naturalParams(q);
    names{end+1} = sprintf('c = %.1f N s/m (\\zeta = %.2g)', cs(k), nk.zeta0); %#ok<AGROW>
end
plot(D1.t - D1.t(1), 1000*D1.x, 'o', 'Color', red, 'MarkerFaceColor', red, 'MarkerSize', 5);
names{end+1} = 'Lab 1 run D1 (measured extremes)';
finish('t (s)', 'x (mm)', names); xlim([0 1.5]);
save1(f, outDir, 'fig1_free_regimes.png');

% ---- Figure 3: friction, D1 and D2 release amplitudes -----------------------
f = newFig(6.5, 3.0);
x0s = [D1.x(1) D2.x(1)];         % release amplitudes of runs D1 and D2 [m]
tags = {sprintf('(a) %.1f mm release (D1)', 1000*x0s(1)), sprintf('(b) %.1f mm release (D2)', 1000*x0s(2))};
for k = 1:2
    subplot(1, 2, k); hold on;
    r = runTwin(p, freeIn(x0s(k), 1.5), 'cart');
    plot(r.t, 1000*r.sig.x, 'Color', grey, 'LineWidth', 1.2);
    q = p; q.frictionOn = true; q.Fc = 0;  r = runTwin(q, freeIn(x0s(k), 1.5), 'cart');
    plot(r.t, 1000*r.sig.x, 'Color', blue, 'LineWidth', 1.2);
    q = p; q.frictionOn = true; q.cf = 0; q.Fc = 0.5; r = runTwin(q, freeIn(x0s(k), 1.5), 'cart');
    plot(r.t, 1000*r.sig.x, 'Color', red, 'LineWidth', 1.2);
    title(tags{k}, 'FontWeight', 'normal');
    finish('t (s)', 'x (mm)', {'no added friction', 'viscous c_f = 5 N s/m', 'Coulomb F_c = 0.5 N'});
    xlim([0 1.5]);
end
save1(f, outDir, 'fig2_friction_free.png');

% ---- Figure 4: engaged cart, step and sine in y_m ---------------------------
f = newFig(6.5, 3.0);
subplot(1, 2, 1); hold on;
st = struct('type', 'step', 'amp', 0.010, 'freqHz', 2, 'tStep', 0.2, 'x0', 0, 'v0', 0, 'tEnd', 1.2);
r = runTwin(pe, st, 'cart');
plot(r.t, 1000*r.sig.ym, ':', 'Color', grey, 'LineWidth', 1.2);
plot(r.t, 1000*r.sig.x, 'Color', blue, 'LineWidth', 1.4);
q = pe; q.frictionOn = true; q.Fc = 0; r = runTwin(q, st, 'cart');
plot(r.t, 1000*r.sig.x, 'Color', orange, 'LineWidth', 1.4);
title('(a) 10 mm step in y_m', 'FontWeight', 'normal');
finish('t (s)', 'x (mm)', {'y_m', 'x, no friction', 'x, c_f = 5 N s/m'}, 'southeast');
axis([0 1.2 0 11]);
subplot(1, 2, 2); hold on;
n = naturalParams(pe); fn = n.wn1/(2*pi);
for fr = [2 fn]
    si = struct('type', 'sine', 'amp', 0.010, 'freqHz', fr, 'tStep', 0, 'x0', 0, 'v0', 0, 'tEnd', 3);
    r = runTwin(pe, si, 'cart');
    plot(r.t, 1000*r.sig.x, 'LineWidth', 1.1);
end
title('(b) 10 mm sine in y_m', 'FontWeight', 'normal');
finish('t (s)', 'x (mm)', {'2 Hz', sprintf('%.2f Hz (\\omega_{n1})', fn)}, 'southoutside');
xlim([0 2]);
save1(f, outDir, 'fig3_engaged_step_sine.png');

% ---- Figure 5: DC motor module ------------------------------------------------
f = newFig(6.5, 2.8);
subplot(1, 3, 1);
ms = struct('type', 'step', 'amp', 1, 'freqHz', 2, 'tStep', 0.05, 'x0', 0, 'v0', 0, 'tEnd', 0.4);
r = runTwin(p, ms, 'motor');
plot(r.t, r.sig.omega, 'Color', blue, 'LineWidth', 1.4);
title('(a) speed, unit command step', 'FontWeight', 'normal'); finish('t (s)', '\omega_m (rad/s)', {});
[nm, dm] = tfMotor(p); w = logspace(-1, log10(1585), 600); H = evalFRF(nm, dm, w);
subplot(1, 3, 2); loglog(w, abs(H), 'Color', blue, 'LineWidth', 1.4);
title('(b) |Y_m/U|', 'FontWeight', 'normal'); finish('\omega (rad/s)', 'm per unit u', {});
subplot(1, 3, 3); semilogx(w, unwrap(angle(H))*180/pi, 'Color', blue, 'LineWidth', 1.4);
title('(c) phase of Y_m/U', 'FontWeight', 'normal'); finish('\omega (rad/s)', 'phase (deg)', {});
save1(f, outDir, 'fig4_motor.png');

% ---- Figure 6: cart FRFs and poles ---------------------------------------------
f = newFig(6.5, 2.8);
w = logspace(0, log10(1585), 800);
[nf, df] = tfCart(p, 'force'); [ny, dy] = tfCart(pe, 'motor');
HF = evalFRF(nf, df, w) * p.k0; HY = evalFRF(ny, dy, w);
subplot(1, 3, 1); loglog(w, abs(HF), 'Color', blue, 'LineWidth', 1.3); hold on;
loglog(w, abs(HY), 'Color', orange, 'LineWidth', 1.3);
title('(a) magnitude', 'FontWeight', 'normal'); finish('\omega (rad/s)', '|H|', {'k_0 X/F', 'X/Y_m'}, 'southwest');
subplot(1, 3, 2); hold on;
pf = roots(df); py = roots(dy);
plot(real(pf), imag(pf), 'x', 'Color', blue, 'MarkerSize', 9, 'LineWidth', 2);
plot(real(py), imag(py), 'x', 'Color', orange, 'MarkerSize', 9, 'LineWidth', 2);
line([-10 2], [0 0], 'Color', grey); line([0 0], [-45 45], 'Color', grey);
title('(b) poles', 'FontWeight', 'normal'); finish('Re(s) (rad/s)', 'Im(s) (rad/s)', {'X/F', 'X/Y_m'}, 'west');
axis([-10 2 -45 45]);
subplot(1, 3, 3); semilogx(w, unwrap(angle(HF))*180/pi, 'Color', blue, 'LineWidth', 1.3); hold on;
semilogx(w, unwrap(angle(HY))*180/pi, 'Color', orange, 'LineWidth', 1.3);
title('(c) phase', 'FontWeight', 'normal'); finish('\omega (rad/s)', 'phase (deg)', {'X/F', 'X/Y_m'}, 'northeast');
save1(f, outDir, 'fig5_frf_poles.png');

% ---- Figure 7: pointwise estimates on the ideal prototype ----------------------
f = newFig(6.5, 3.0);
n = naturalParams(p);
% Ideal normalized prototype from the team's functions: X/F divided by its DC gain
% is exactly 1/(1 - r^2 + j 2 zeta r) for this second-order cart.
[nf, df] = tfCart(p, 'force'); H0 = nf(end)/df(end);
wsel = linspace(0.2, 3, 60) * n.wn0; [wnE, zE] = deal(zeros(size(wsel)));
for k = 1:numel(wsel)
    e = pointwiseEstimate(wsel(k), evalFRF(nf, df, wsel(k)) / H0);
    wnE(k) = e.wnEst; zE(k) = e.zetaEst;
end
legTxt = {sprintf('\\omega_{n,est} (exact: %.2f rad/s)', n.wn0), sprintf('\\zeta_{est} (exact: %.3f)', n.zeta0)};
if exist('yyaxis') > 0   % MATLAB: plotyy's twin axes upset the R2026a renderer
    yyaxis left;  h1 = plot(wsel, wnE, '-o', 'LineWidth', 1.4, 'MarkerSize', 3);
    ylim([0 30]); ylabel('\omega_{n,est} (rad/s)');
    yyaxis right; h2 = plot(wsel, zE, '-s', 'LineWidth', 1.4, 'MarkerSize', 3);
    ylim([0 0.5]); ylabel('\zeta_{est}');
    xlabel('selected \omega (rad/s)'); grid on; set(gca, 'FontSize', 9);
    set(gca, 'Position', [0.10 0.17 0.78 0.76]);   % room for both y labels
else                 % GNU Octave has no yyaxis
    [ax, h1, h2] = plotyy(wsel, wnE, wsel, zE);
    set(h1, 'LineWidth', 1.4, 'Marker', 'o', 'MarkerSize', 3); set(h2, 'LineWidth', 1.4, 'Marker', 's', 'MarkerSize', 3);
    set(ax(1), 'YLim', [0 30]); set(ax(2), 'YLim', [0 0.5]);
    ylabel(ax(1), '\omega_{n,est} (rad/s)'); ylabel(ax(2), '\zeta_{est}');
    xlabel('selected \omega (rad/s)'); grid(ax(1), 'on'); set(ax, 'FontSize', 9);
    set(ax, 'Position', [0.10 0.17 0.78 0.76]);
end
legend([h1 h2], legTxt, 'Location', 'east', 'FontSize', 8);
save1(f, outDir, 'fig6_pointwise.png');

% ---- Figure 8: true, sensor and filtered acceleration --------------------------
f = newFig(6.5, 3.0);
fr = [2 5]; tags = {'(a) 2 Hz', '(b) 5 Hz'};
for k = 1:2
    si = struct('type', 'sine', 'amp', 0.010, 'freqHz', fr(k), 'tStep', 0, 'x0', 0, 'v0', 0, 'tEnd', 2);
    r = runTwin(pe, si, 'twin');
    sel = r.t >= 1.5;
    subplot(1, 2, k); hold on;
    plot(r.t(sel), r.sig.aTrue(sel), 'Color', blue, 'LineWidth', 1.3);
    plot(r.t(sel), r.sig.aSensor(sel), '--', 'Color', orange, 'LineWidth', 1.3);
    plot(r.t(sel), r.sig.aFilt(sel), 'Color', purple, 'LineWidth', 1.3);
    title(tags{k}, 'FontWeight', 'normal');
    if k == 1
        finish('t (s)', 'a (m/s^2)', {'true acceleration', 'accelerometer output', 'RC filtered'}, 'southoutside');
    else
        finish('t (s)', 'a (m/s^2)', {});
    end
end
save1(f, outDir, 'fig7_sensor_filter.png');
fprintf('Figures written to %s\n', outDir);
end

% =============================================================================
function fig1_schematic(p, outDir)
f = newFig(6.5, 2.6);
subplot(1, 2, 1); hold on; axis equal; axis off;
fill([-60 -40 -40 -60], [-8 -8 12 12], [0.25 0.25 0.28]);  text(-50, 17, 'motor', 'HorizontalAlignment', 'center');
spring(-40, -10, 2); text(-25, 9, 'k_c', 'HorizontalAlignment', 'center');
fill([-10 10 10 -10], [-6 -6 10 10], [0.8 0.15 0.15]);   text(0, 2, 'm', 'Color', 'w', 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
spring(10, 40, 2); text(25, 9, 'k_0', 'HorizontalAlignment', 'center');
fill([40 43 43 40], [-10 -10 16 16], [0.5 0.5 0.5]);
line([-62 45], [-8 -8], 'Color', [0.4 0.4 0.4], 'LineWidth', 2);
annotation_arrow(0, 14, 12, 14); text(14, 14, 'x', 'FontAngle', 'italic');
annotation_arrow(-56, -12, -46, -12); text(-44, -12, 'y_m', 'FontAngle', 'italic');
title('(a) engaged OSCAR', 'FontWeight', 'normal');
subplot(1, 2, 2); hold on; axis equal; axis off;
fill([-10 10 10 -10], [-8 -8 8 8], [0.8 0.15 0.15]); text(0, 0, 'm', 'Color', 'w', 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
annotation_arrow(10, 4, 30, 4);   text(31, 4, 'F(t)');
annotation_arrow(-10, 4, -30, 4);  text(-32, 4, 'k_0x + k_c(x - y_m)', 'HorizontalAlignment', 'right');
annotation_arrow(-10, -4, -30, -4); text(-32, -4, 'c_0v + F_f', 'HorizontalAlignment', 'right');
annotation_arrow(0, -8, 0, -20);  text(2, -18, 'mg');
annotation_arrow(0, 8, 0, 20);    text(2, 18, 'N');
annotation_arrow(14, -14, 26, -14); text(27, -14, '+x', 'FontAngle', 'italic');
axis([-78 42 -24 24]);
title('(b) free-body diagram', 'FontWeight', 'normal');
save1(f, outDir, 'fig0_schematic_fbd.png');
end

function spring(x1, x2, y)
n = 8; xs = linspace(x1, x2, 2*n + 3); ys = y + [0, 3*(-1).^(1:2*n+1), 0]; ys([2 end-1]) = y;
plot(xs, ys, 'k', 'LineWidth', 1.1);
end

function annotation_arrow(x1, y1, x2, y2)
plot([x1 x2], [y1 y2], 'k', 'LineWidth', 1.2);
a = atan2(y2 - y1, x2 - x1); L = 2.5;
plot([x2, x2 - L*cos(a - 0.4)], [y2, y2 - L*sin(a - 0.4)], 'k', 'LineWidth', 1.2);
plot([x2, x2 - L*cos(a + 0.4)], [y2, y2 - L*sin(a + 0.4)], 'k', 'LineWidth', 1.2);
end

function in = freeIn(x0, tEnd)
in = struct('type', 'free', 'amp', 0, 'freqHz', 2, 'tStep', 0, 'x0', x0, 'v0', 0, 'tEnd', tEnd);
end

function f = newFig(wIn, hIn)
f = figure('Visible', 'off', 'Color', 'w', 'Units', 'inches', 'Position', [1 1 wIn hIn], ...
    'PaperUnits', 'inches', 'PaperPosition', [0 0 wIn hIn], 'PaperSize', [wIn hIn]);
end

function finish(xl, yl, leg, loc)
if nargin < 4, loc = 'northeast'; end
xlabel(xl); ylabel(yl); grid on; box on; set(gca, 'FontSize', 9);
if ~isempty(leg), legend(leg, 'Location', loc, 'FontSize', 7); end
end

function save1(f, outDir, name)
print(f, fullfile(outDir, name), '-dpng', '-r200');
close(f);
end
