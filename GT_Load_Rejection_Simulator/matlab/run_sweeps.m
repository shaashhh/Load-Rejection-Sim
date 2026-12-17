%RUN_SWEEPS  Parametric sensitivity and the fuel-valve optimisation map.
clear; base = gt_params(); base.tend = 8;
S = struct();
% 1) valve closing rate x minimum fuel limit (optimisation map)
S.rates  = [0.5 0.75 1 1.5 2 3 5 8 12];
S.floors = [0.12 0.15 0.18 0.22];
S.Npk = zeros(numel(S.floors), numel(S.rates)); S.flame = S.Npk; S.trip = S.Npk; S.phimin = S.Npk;
for a = 1:numel(S.floors)
  for b = 1:numel(S.rates)
    p = base; p.Wmin = S.floors(a); p.rate_dn = S.rates(b);
    R = gt_simulate(p);
    S.Npk(a,b) = R.kpi.N_peak; S.flame(a,b) = R.kpi.flameout; S.trip(a,b) = R.kpi.tripped; S.phimin(a,b) = R.kpi.phi_min;
    fprintf('floor %.2f rate %5.2f  Npk %.4f  flameout %d trip %d phimin %.3f\n', S.floors(a), S.rates(b), S.Npk(a,b), S.flame(a,b), S.trip(a,b), S.phimin(a,b));
  end
end
% 2) one-at-a-time sensitivities
sw = {'H', [2 3 4 5 6 8 10]; 'droop', [0.02 0.03 0.04 0.05 0.06]; ...
      'T1', 273.15 + [0 10 15 20 30 40 45]; 'rej_frac', [0.25 0.5 0.75 1.0]; ...
      'load_frac', [0.25 0.5 0.75 1.0]; 'fuel', [1 2 3]};
for k = 1:size(sw,1)
  nm = sw{k,1}; vals = sw{k,2}; out = zeros(numel(vals), 9);
  for j = 1:numel(vals)
    p = base; p.(nm) = vals(j); R = gt_simulate(p); i0 = R.snap.i0;
    out(j,:) = [vals(j), R.kpi.N_peak, R.kpi.t_peak, R.kpi.load0_MW, R.ts.T4(i0), R.ts.eta_th(i0), ...
                R.ts.Pnet(i0)/max(R.ts.Xfuel(i0),1), R.kpi.phi_min, R.kpi.flameout];
    fprintf('%s = %.3f  Npk %.4f  load %.2f MW\n', nm, vals(j), R.kpi.N_peak, R.kpi.load0_MW);
  end
  S.(['sens_' nm]) = out;
end
save('-v7', fullfile('..','data','sweeps.mat'), 'S');
