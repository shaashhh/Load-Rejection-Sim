function R = gt_simulate(par)
%GT_SIMULATE  Run one load-rejection transient and post-process it.
%   R = gt_simulate(par)   (par from gt_params, edited as needed)
%   R.ts : time histories     R.kpi : key performance indicators
%   R.snap : cycle state points at t0-, peak speed and end of run
if nargin < 1, par = gt_params(); end
par = gt_design(par);
Pr  = gt_props_load(par.fuel);
[par, x0, info] = gt_init(par, Pr);
flags = struct('flame', 1, 'trip', 0);
sc = [1e-7 1e-5 10 1e-6 1e-7 1e-7];
T = []; X = []; F = [];
segs = [0 par.t0; par.t0 par.tend];
for k = 1:2
    tA = segs(k,1); tB = segs(k,2); xA = x0;
    while tA < tB - 1e-9
        opt = odeset('RelTol',par.reltol,'AbsTol',sc,'MaxStep',0.05, ...
              'Events', @(t,x) gt_events(t,x,par,Pr,flags));
        [t, x, te, ~, ie] = ode15s(@(t,x) gt_rhs(t,x,par,Pr,flags), [tA tB], xA, opt);
        T = [T; t]; X = [X; x]; F = [F; repmat([flags.flame flags.trip], numel(t), 1)]; %#ok<AGROW>
        tA = t(end); xA = x(end,:)';
        if ~isempty(ie) && tA < tB - 1e-9
            if any(ie == 1), flags.trip = 1; flags.flame = 0; end
            if any(ie == 2), flags.flame = 0; end
            if any(ie == 1) && ~isfield(info,'t_trip'), info.t_trip = te(1); end
            if any(ie == 2) && ~isfield(info,'t_flameout'), info.t_flameout = te(end); end
        end
    end
    x0 = xA;
end
% remove duplicate time stamps from segment joins
[T, iu] = unique(T, 'last'); X = X(iu,:); F = F(iu,:);
% ---- post-processing
n = numel(T);
names = {'N','Wf','Wfs','Wd','T2','T3','T4','p2','p3','pic','ma','mf','mt','Wt','Wc','Pnet','Pload', ...
         'eta_c','eta_t','SM','mc','Nc','phi_pz','y','eta_th','Qf','h2','h3','h4','R3'};
for j = 1:numel(names), ts.(names{j}) = zeros(n,1); end
for i = 1:n
    a = gt_algebra(T(i), X(i,:)', par, Pr, struct('flame',F(i,1),'trip',F(i,2)));
    for j = 1:numel(names), ts.(names{j})(i) = a.(names{j}); end
end
ts.t = T; ts.X = X; ts.flame = F(:,1); ts.trip = F(:,2);
ts.speed_rpm = ts.N*60*par.f_grid;          % 2-pole generator: rpm = 60 f
ts.KE = par.H*par.Prated*ts.N.^2;           % rotor kinetic energy, J
ts.U3 = X(:,3);
ts = gt_exergy(ts, par, Pr);
R.ts = ts; R.par = par; R.Pr = Pr; R.info = info;
% ---- KPIs
[Npk, ipk] = max(ts.N);
R.kpi.N_peak = Npk;  R.kpi.overspeed_pct = (Npk-1)*100;  R.kpi.t_peak = ts.t(ipk) - par.t0;
R.kpi.N_final = ts.N(end);
R.kpi.tripped = any(ts.trip);  R.kpi.flameout = any(~ts.flame & ~ts.trip) || isfield(info,'t_flameout');
R.kpi.phi_min = min(ts.phi_pz(ts.t >= par.t0 & ts.flame > 0));
if isempty(R.kpi.phi_min), R.kpi.phi_min = NaN; end
R.kpi.SM_min = min(ts.SM);  R.kpi.T4_max = max(ts.T4);
R.kpi.load0_MW = par.load0/1e6; R.kpi.load_limited = info.limited;
R.kpi.dNdt_max = max(gradient(ts.N, ts.t));
i0 = find(ts.t <= par.t0, 1, 'last');
after = ts.t >= par.t0 & ts.t <= ts.t(ipk);
R.kpi.E_fuel_to_peak = trapz(ts.t(after), ts.Qf(after));          % J, fuel energy burnt t0 -> peak
R.kpi.dKE_peak = ts.KE(ipk) - ts.KE(i0);                          % J, energy absorbed by rotor
R.kpi.dU3_peak = ts.U3(i0) - ts.U3(ipk);                          % J, energy released from combustor volume
% settle time: last time |N-Nfinal| > 0.5 %
idx = find(abs(ts.N - ts.N(end)) > 0.005, 1, 'last');
if isempty(idx), R.kpi.t_settle = 0; else, R.kpi.t_settle = ts.t(idx) - par.t0; end
% ---- cycle snapshots
R.snap.pre  = gt_cycle_states(ts, i0, par, Pr);
R.snap.peak = gt_cycle_states(ts, ipk, par, Pr);
R.snap.post = gt_cycle_states(ts, n, par, Pr);
R.snap.i0 = i0; R.snap.ipk = ipk;
end
