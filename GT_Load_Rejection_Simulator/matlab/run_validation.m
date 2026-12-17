%RUN_VALIDATION  Checks used in Chapter 3 of the report.
%  1) steady-state first-law closure at the design point
%  2) comparison with a constant-cp hand calculation (cold/hot air standard)
%  3) solver-tolerance independence of the peak overspeed
%  4) speed response against a Rowen-type benchmark model
clear; par0 = gt_params();
R = gt_simulate(par0); ts = R.ts; i = R.snap.i0; P = R.par; Pr = R.Pr;
h1 = gt_mix(Pr,'h',P.T1,0);
Ein  = ts.ma(i)*h1 + ts.mf(i)*Pr.LHV;
Eout = ts.mt(i)*ts.h4(i) + ts.Wt(i) - ts.Wc(i);
V.closure_pct = 100*(Ein - Eout)/(ts.mf(i)*Pr.LHV);
V.mass_pct = 100*(ts.ma(i) + ts.mf(i) - ts.mt(i))/ts.mt(i);
% hand calculation: cp_air = 1.005, gamma 1.4; cp_gas = 1.148, gamma 1.333
pic = ts.pic(i); T1 = P.T1; ec = P.eta_c0; et = P.eta_t0;
T2h = T1*(1 + (pic^(0.4/1.4) - 1)/ec);
T3h = ts.T3(i);
pt  = ts.p3(i)/(P.p1*(1+P.dp_exh));
T4h = T3h*(1 - et*(1 - pt^(-0.333/1.333)));
wc_h = 1.005*(T2h - T1); wt_h = 1.148*(T3h - T4h);
mf_h = ts.ma(i)*1.148*(T3h - T2h)/(Pr.LHV/1e3 - 1.148*(T3h-298.15));
V.hand = [T2h, T4h, wc_h, wt_h, mf_h];
V.model = [ts.T2(i), ts.T4(i), ts.Wc(i)/ts.ma(i)/1e3, ts.Wt(i)/ts.mt(i)/1e3, ts.mf(i)];
V.hand_eta = ((ts.ma(i)+mf_h)*wt_h - ts.ma(i)*wc_h)/(mf_h*Pr.LHV/1e3);
V.model_eta = ts.Pnet(i)/ts.Qf(i);
% tolerance independence
p2 = par0; p2.reltol = 1e-7; R2 = gt_simulate(p2);
V.Npk_tol = [R.kpi.N_peak, R2.kpi.N_peak];
% benchmark
B = gt_rowen(R);
V.rowen_Npk = B.N_peak; V.rowen_tpk = B.t_peak;
V.model_Npk = R.kpi.N_peak; V.model_tpk = R.kpi.t_peak;
disp(V)
save('-v7', fullfile('..','data','validation.mat'), 'V', 'B');
