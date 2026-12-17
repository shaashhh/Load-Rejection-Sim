function par = gt_design(par)
%GT_DESIGN  Size the machine at the ISO design point with natural gas.
%   Adds Kt (turbine flow constant), dhs0, Q0 (rated heat input, W),
%   Prated (net shaft power, W) and Ploss0 (losses at rated speed, W).
Pr  = gt_props_load(1);
d   = par; d.T1 = par.Tref; d.p1 = par.pref;
c   = gt_compressor(d, Pr, 1, par.pi0);                 % on reference line -> ma = ma0
ma  = c.ma;
% fuel flow that gives TIT0:  (ma+mf) h3 = ma h2 + mf LHV
res = @(mf) gt_mix(Pr,'T_h', (ma*c.h2 + mf*Pr.LHV)/(ma+mf), mf/(ma+mf)*(1+Pr.AFRst)) - par.TIT0;
mf0 = fzero(res, [0.1 5]);
y3  = mf0/(ma+mf0)*(1+Pr.AFRst);
p3  = par.pi0*par.pref*(1-par.dp_comb);
p4  = par.pref*(1+par.dp_exh);
mt  = ma + mf0;
par.Kt = mt*sqrt(par.TIT0)/sqrt(p3^2 - p4^2);
R3  = gt_mix(Pr,'R',[],y3);
h3  = gt_mix(Pr,'h',par.TIT0,y3);
T4s = gt_mix(Pr,'T_s0', gt_mix(Pr,'s0',par.TIT0,y3) - R3*log(p3/p4), y3);
par.dhs0 = h3 - gt_mix(Pr,'h',T4s,y3);
Wt  = mt*par.eta_t0*par.dhs0;
par.Q0     = mf0*Pr.LHV;                               % rated heat input, W
par.Prated = (Wt - c.W)/(1 + par.loss_frac);           % rated net power, W
par.Ploss0 = par.loss_frac*par.Prated;
par.design = struct('ma',ma,'mf',mf0,'T2',c.T2,'p3',p3,'p4',p4,'Wt',Wt,'Wc',c.W, ...
                    'eta_th',par.Prated/par.Q0,'T4',gt_mix(Pr,'T_h',h3-par.eta_t0*par.dhs0,y3));
end
