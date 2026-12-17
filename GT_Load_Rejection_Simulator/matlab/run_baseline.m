%RUN_BASELINE  Baseline full-load rejection and four comparison scenarios.
%  Saves results to ../data/scenarios.mat and draws an 8-panel figure.
clear; base = gt_params();
sc = {'Baseline (full load, NG)', struct();
      'Slow fuel valve (0.5 pu/s)', struct('rate_dn', 0.5);
      'Low minimum fuel (0.12 pu)', struct('Wmin', 0.12);
      'Hydrogen fuel', struct('fuel', 3);
      'Hot day 45 degC', struct('T1', 318.15);
      '50 % load rejection', struct('rej_frac', 0.5)};
out = struct();
for k = 1:size(sc,1)
    p = base; f = fieldnames(sc{k,2});
    for j = 1:numel(f), p.(f{j}) = sc{k,2}.(f{j}); end
    R = gt_simulate(p);
    fprintf('%-30s Npk %.4f tpk %.2f trip %d flameout %d phimin %.3f load %.2f MW\n', sc{k,1}, ...
        R.kpi.N_peak, R.kpi.t_peak, R.kpi.tripped, R.kpi.flameout, R.kpi.phi_min, R.kpi.load0_MW);
    o.name = sc{k,1}; o.ts = rmfield(R.ts, 'X'); o.kpi = R.kpi; o.snap = R.snap;
    o.par = R.par; o.fuel = R.Pr.name; o.phiLBO = R.Pr.phiLBO;
    out.(sprintf('s%d', k)) = o;
    if k == 1, R1 = R; end
end
save('-v7', fullfile('..','data','scenarios.mat'), 'out');
fig = figure('Name', 'Baseline load rejection', 'Position', [50 50 1400 900], 'Visible', 'off');
views = {'speed','power','temps','fuel','Ts','Pv','map','exergy'};
for k = 1:8, ax = subplot(2,4,k); gt_plot(ax, R1, views{k}); end
print(fig, fullfile('..','data','baseline_matlab.png'), '-dpng', '-r150');
