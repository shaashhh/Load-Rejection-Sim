function gt_plot(ax, R, which, snapT)
%GT_PLOT  Draw one result view into axes ax.  Used by gt_app and run_baseline.
%   which: 'speed' 'power' 'temps' 'fuel' 'Ts' 'Pv' 'map' 'exergy'
%   snapT (optional, for 'Ts'/'Pv'): extra time (s after breaker opening) to draw
ts = R.ts; par = R.par; tt = ts.t - par.t0;
cla(ax); hold(ax,'on'); grid(ax,'on'); box(ax,'on');
c1 = [0.00 0.45 0.74]; c2 = [0.85 0.33 0.10]; c3 = [0.47 0.67 0.19]; c4 = [0.49 0.18 0.56]; cg = [0.5 0.5 0.5];
switch which
  case 'speed'
    plot(ax, tt, 100*ts.N, 'Color', c1, 'LineWidth', 2);
    plot(ax, [tt(1) tt(end)], 100*par.Ntrip*[1 1], '--', 'Color', c2, 'LineWidth', 1.2);
    plot(ax, [tt(1) tt(end)], [100 100], ':', 'Color', cg);
    [~, ip] = max(ts.N);
    plot(ax, tt(ip), 100*ts.N(ip), 'o', 'MarkerFaceColor', c1, 'MarkerEdgeColor', 'k');
    text(ax, tt(ip)+0.3, 100*ts.N(ip)+0.3, sprintf('Peak %.2f %% at %.2f s', 100*ts.N(ip), tt(ip)));
    text(ax, tt(end)*0.55, 100*par.Ntrip-0.6, sprintf('Overspeed trip %.0f %%', 100*par.Ntrip), 'Color', c2);
    ylabel(ax, 'Shaft speed (% of 3000 rpm)'); title(ax, 'Rotor speed after breaker opening');
    ylim(ax, [min(100*ts.N)-1, max(100*par.Ntrip, 100*max(ts.N))+1.5]);
  case 'power'
    plot(ax, tt, ts.Wt/1e6, 'Color', c2, 'LineWidth', 2);
    plot(ax, tt, ts.Wc/1e6, 'Color', c1, 'LineWidth', 2);
    plot(ax, tt, ts.Pnet/1e6, 'Color', c3, 'LineWidth', 2);
    plot(ax, tt, ts.Pload/1e6, '--k', 'LineWidth', 1.2);
    legend(ax, {'Turbine W_T','Compressor W_C','Net shaft P_{net}','Electrical load'}, 'Location', 'northeast');
    ylabel(ax, 'Power (MW)'); title(ax, 'Power balance on the shaft');
  case 'temps'
    plot(ax, tt, ts.T3, 'Color', c2, 'LineWidth', 2);
    plot(ax, tt, ts.T4, 'Color', c4, 'LineWidth', 2);
    plot(ax, tt, ts.T2, 'Color', c1, 'LineWidth', 2);
    legend(ax, {'T_3 turbine inlet','T_4 exhaust','T_2 compressor exit'}, 'Location', 'northeast');
    ylabel(ax, 'Temperature (K)'); title(ax, 'Gas-path temperatures');
  case 'fuel'
    plot(ax, tt, ts.Wd, ':', 'Color', cg, 'LineWidth', 1.5);
    plot(ax, tt, ts.Wf, 'Color', c1, 'LineWidth', 2);
    plot(ax, tt, ts.Wfs.*ts.flame, 'Color', c2, 'LineWidth', 2);
    plot(ax, tt, ts.phi_pz, 'Color', c3, 'LineWidth', 2);
    plot(ax, [tt(1) tt(end)], R.Pr.phiLBO*[1 1], '--', 'Color', c3);
    text(ax, tt(end)*0.6, R.Pr.phiLBO-0.05, 'Lean blow-out limit', 'Color', c3);
    legend(ax, {'Governor demand','Valve position','Fuel to burners','\phi primary zone'}, 'Location', 'northeast');
    ylabel(ax, 'Fuel (pu of rated heat input) / \phi (-)'); title(ax, 'Fuel control and flame stability');
  case 'exergy'
    plot(ax, tt, ts.Xfuel/1e6, 'k', 'LineWidth', 2);
    plot(ax, tt, ts.Pnet/1e6, 'Color', c3, 'LineWidth', 2);
    plot(ax, tt, ts.Xd_cc/1e6, 'Color', c2, 'LineWidth', 2);
    plot(ax, tt, ts.X_exh/1e6, 'Color', c4, 'LineWidth', 2);
    plot(ax, tt, ts.Xd_t/1e6, 'Color', c1, 'LineWidth', 1.5);
    plot(ax, tt, ts.Xd_c/1e6, '--', 'Color', c1, 'LineWidth', 1.5);
    legend(ax, {'Fuel exergy in','Net shaft power','Combustor destruction','Exhaust loss','Turbine destruction','Compressor destruction'}, 'Location', 'northeast');
    ylabel(ax, 'Exergy rate (MW)'); title(ax, 'Second-law (exergy) accounting');
  case {'Ts','Pv'}
    S = {R.snap.pre, R.snap.peak, R.snap.post}; lab = {'Before rejection','Peak overspeed','New steady state'};
    col = {c2, c4, c1};
    if nargin > 3 && ~isempty(snapT)
        [~, i] = min(abs(tt - snapT)); S{end+1} = gt_cycle_states(ts, i, par, R.Pr);
        lab{end+1} = sprintf('t = %.2f s', tt(i)); col{end+1} = [0 0 0];
    end
    h = zeros(1, numel(S));
    for k = 1:numel(S)
        if strcmp(which,'Ts'), X = S{k}.path.s/1e3; Y = S{k}.path.T; xs = S{k}.s/1e3; ys = S{k}.T;
        else, X = S{k}.path.v; Y = S{k}.path.p/1e5; xs = S{k}.v; ys = S{k}.p/1e5; end
        h(k) = plot(ax, X, Y, 'Color', col{k}, 'LineWidth', 2);
        plot(ax, xs, ys, 'o', 'Color', col{k}, 'MarkerFaceColor', col{k});
        if k == 1, for j = 1:4, text(ax, xs(j), ys(j), sprintf('  %d', j), 'FontWeight', 'bold'); end, end
    end
    legend(ax, h, lab, 'Location', 'northwest');
    if strcmp(which,'Ts')
        xlabel(ax, 'Specific entropy s - s_{ref} (kJ/kg K)'); ylabel(ax, 'Temperature (K)'); title(ax, 'Brayton cycle on the T-s diagram');
    else
        xlabel(ax, 'Specific volume (m^3/kg)'); ylabel(ax, 'Pressure (bar)'); title(ax, 'Brayton cycle on the P-v diagram');
    end
    if strcmp(which,'Ts'), return; end
  case 'map'
    for Nc = 0.90:0.05:1.10
        pr = linspace(0.55, 1.15, 40)*(1 + (par.pi0-1)*Nc^2);
        mc = par.ma0*Nc*(1 + par.ks*(1 - pr/(1 + (par.pi0-1)*Nc^2)));
        hs = plot(ax, mc, pr, ':', 'Color', cg);
        text(ax, mc(1), pr(1), sprintf('%.2f ', Nc), 'Color', cg, 'HorizontalAlignment', 'right');
    end
    mcs = linspace(55, 100, 50);
    hsl = plot(ax, mcs, 1 + (par.pi0-1)*par.surge_k*(mcs/par.ma0).^2, 'Color', c2, 'LineWidth', 2);
    htr = plot(ax, ts.mc, ts.pic, 'Color', c1, 'LineWidth', 2);
    plot(ax, ts.mc(1), ts.pic(1), 'o', 'MarkerFaceColor', c2, 'MarkerEdgeColor', 'k');
    plot(ax, ts.mc(end), ts.pic(end), 's', 'MarkerFaceColor', c1, 'MarkerEdgeColor', 'k');
    legend(ax, [hs hsl htr], {'Speed lines (N_c)','Surge line','Transient path'}, 'Location', 'northwest');
    ylim(ax, [5 17]);
    xlabel(ax, 'Corrected air flow (kg/s)'); ylabel(ax, 'Pressure ratio p_2/p_1');
    title(ax, sprintf('Compressor map - minimum surge margin %.1f %%', 100*min(ts.SM)));
    xlim(ax, [55 100]);
end
if ~any(strcmp(which, {'Ts','Pv','map'})), xlabel(ax, 'Time after breaker opening (s)'); xlim(ax, [tt(1) tt(end)]); end
hold(ax,'off');
end
