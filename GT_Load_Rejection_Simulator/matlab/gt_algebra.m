function a = gt_algebra(t, x, par, Pr, flags)
%GT_ALGEBRA  All algebraic quantities of the model for state x at time t.
%   x = [N; m3; U3; mF3; Wf; Wfs]
%     N   shaft speed (pu)               m3  gas mass in combustor volume (kg)
%     U3  internal energy in volume (J)  mF3 fuel-derived mass in volume (kg)
%     Wf  fuel valve position (pu of rated heat input)
%     Wfs fuel actually reaching the burners after the manifold lag (pu)
N = x(1); m3 = x(2); U3 = x(3); mF3 = x(4); Wf = x(5); Wfs = x(6);
a.N = N; a.Wf = Wf; a.Wfs = Wfs; a.t = t;
z   = min(max(mF3/m3, 0), 0.2);                       % fuel mass fraction of the gas
a.y = min(z*(1+Pr.AFRst), 1);                         % stoichiometric-products fraction
a.R3 = gt_mix(Pr,'R',[],a.y);
a.T3 = gt_mix(Pr,'T_u', U3/m3, a.y);
a.p3 = m3*a.R3*a.T3/par.V3;
a.p4 = par.p1*(1+par.dp_exh);
a.p2 = a.p3/(1-par.dp_comb);
c   = gt_compressor(par, Pr, N, a.p2/par.p1);
tb  = gt_turbine(par, Pr, N, a.p3, a.T3, a.y, a.p4);
a.ma = c.ma; a.T2 = c.T2; a.h2 = c.h2; a.Wc = c.W; a.eta_c = c.eta;
a.mc = c.mc; a.Nc = c.Nc; a.pic = c.pi; a.SM = c.SM;
a.mt = tb.m; a.h3 = tb.h3; a.h4 = tb.h4; a.T4 = tb.T4; a.Wt = tb.W; a.eta_t = tb.eta;
a.T1 = par.T1; a.p1 = par.p1; a.z = z;
% fuel
a.flame = flags.flame;
a.mf = flags.flame*max(Wfs,0)*par.Q0/Pr.LHV;           % kg/s
a.Qf = a.mf*Pr.LHV;                                   % W
a.phi_pz = (a.mf/max(a.ma,1e-6))*Pr.AFRst/par.pz_frac; % primary-zone equivalence ratio
% shaft
a.Ploss = par.Ploss0*N^2;
a.Pnet  = a.Wt - a.Wc - a.Ploss;
if t < par.t0, a.Pload = par.load0; else, a.Pload = par.load0*(1-par.rej_frac); end
% governor (droop) with load-reference reset on breaker opening
if t < par.t0 || ~par.reset_ref, Wset = par.Wf0; else, Wset = par.Wset_after; end
Wd  = Wset + (1 - N)/par.droop;
a.Wd = min(max(Wd, par.Wmin), par.Wmax);
if flags.trip, a.Wd = 0; end
a.eta_th = a.Pnet/max(a.Qf, 1);
end
