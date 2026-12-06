function h = oscarScene(action, h, varargin)
%OSCARSCENE  2-D drawing of OSCAR for the animation panel (no physics here).
%
%   h = oscarScene('create', ax)               draw once, return handles
%   oscarScene('update', h, x, ym, engaged)    move the cart to x [m], motor
%                                               side to ym [m]
%   Motion is exaggerated by h.gain so millimetres are visible.

switch action
    case 'create'
        ax = h;
        cla(ax); hold(ax, 'on');
        axis(ax, 'equal'); axis(ax, [-360 360 -70 95]); axis(ax, 'off');
        h = struct('ax', ax, 'gain', 2);
        c = struct('rail', [0.45 0.45 0.5], 'cart', [0.80 0.15 0.15], ...
                   'motor', [0.25 0.25 0.28], 'spring', [0.1 0.1 0.1]);
        % ground rail and right-hand wall
        fill(ax, [-350 350 350 -350], [-34 -34 -28 -28], c.rail, 'EdgeColor', 'none');
        fill(ax, [330 345 345 330], [-28 -28 70 70], c.rail, 'EdgeColor', 'none');
        % motor block (left)
        fill(ax, [-345 -275 -275 -345], [-20 -20 50 50], c.motor, 'EdgeColor', 'none');
        text(ax, -310, 62, 'Motor', 'HorizontalAlignment', 'center', 'FontSize', 9);
        h.shaft = line(ax, [-275 -250], [15 15], 'Color', c.motor, 'LineWidth', 4);
        % springs, cart, wheels, labels
        h.k0  = line(ax, [0 0], [0 0], 'Color', c.spring, 'LineWidth', 1.5);
        h.kc  = line(ax, [0 0], [0 0], 'Color', c.spring, 'LineWidth', 1.5);
        h.cart = fill(ax, [0 0 0 0], [0 0 0 0], c.cart, 'EdgeColor', [0.4 0 0]);
        h.w1 = line(ax, 0, -22, 'Marker', 'o', 'MarkerSize', 9, 'MarkerFaceColor', 'k', 'Color', 'k');
        h.w2 = line(ax, 0, -22, 'Marker', 'o', 'MarkerSize', 9, 'MarkerFaceColor', 'k', 'Color', 'k');
        h.mLabel  = text(ax, 0, 15, 'm', 'Color', 'w', 'FontWeight', 'bold', ...
            'HorizontalAlignment', 'center', 'FontSize', 12);
        h.k0Label = text(ax, 0, 38, 'k_0', 'HorizontalAlignment', 'center');
        h.kcLabel = text(ax, 0, 38, 'k_c', 'HorizontalAlignment', 'center');
        % displacement arrow from equilibrium
        line(ax, [0 0], [55 85], 'Color', [0.5 0.5 0.5], 'LineStyle', ':');
        h.arrow = line(ax, [0 0], [75 75], 'Color', [0 0.3 0.8], 'LineWidth', 2);
        h.xLabel = text(ax, 0, 88, 'x(t)', 'Color', [0 0.3 0.8], 'HorizontalAlignment', 'center');
        text(ax, 355, 88, sprintf('motion x%d', h.gain), 'FontSize', 8, ...
            'Color', [0.5 0.5 0.5], 'HorizontalAlignment', 'right');
        hold(ax, 'off');
        oscarScene('update', h, 0, 0, false);

    case 'update'
        [x, ym, engaged] = deal(varargin{:});
        xc = 1000 * x * h.gain;                % cart centre [drawing units = mm]
        hw = 70;                               % cart half width
        set(h.cart, 'XData', xc + [-hw hw hw -hw], 'YData', [-15 -15 45 45]);
        set(h.w1, 'XData', xc - 40); set(h.w2, 'XData', xc + 40);
        set(h.mLabel, 'Position', [xc 15 0]);
        [sx, sy] = zigzag(xc + hw, 330, 15);
        set(h.k0, 'XData', sx, 'YData', sy);
        set(h.k0Label, 'Position', [(xc + hw + 330)/2 38 0]);
        shaftEnd = -250 + 1000 * ym * h.gain;
        set(h.shaft, 'XData', [-275 shaftEnd]);
        if engaged
            [sx, sy] = zigzag(shaftEnd, xc - hw, 15);
            set(h.kc, 'XData', sx, 'YData', sy, 'LineStyle', '-');
            set(h.kcLabel, 'Position', [(shaftEnd + xc - hw)/2 38 0], 'String', 'k_c');
        else
            set(h.kc, 'XData', [shaftEnd xc - hw], 'YData', [15 15], 'LineStyle', ':');
            set(h.kcLabel, 'Position', [(shaftEnd + xc - hw)/2 38 0], 'String', 'disengaged');
        end
        set(h.arrow, 'XData', [0 xc]);
        set(h.xLabel, 'Position', [xc/2 88 0]);
end
end

function [x, y] = zigzag(x1, x2, y0)
n = 10; amp = 9;
xs = linspace(x1, x2, 2*n + 3);
ys = y0 + [0, amp * (-1).^(1:2*n+1), 0];
ys(end-1) = y0;  ys(2) = y0;
x = xs; y = ys;
end
