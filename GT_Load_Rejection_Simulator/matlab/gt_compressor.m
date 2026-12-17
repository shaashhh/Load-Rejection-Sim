function c = gt_compressor(par, Pr, N, pic)
%GT_COMPRESSOR  Simplified compressor map (fan-law scaled speed lines).
%   N   : shaft speed, pu of rated;   pic : pressure ratio p2/p1
Nc    = N*sqrt(par.Tref/par.T1);                       % corrected speed
piref = 1 + (par.pi0-1)*Nc^2;                          % pressure ratio on reference line
mc    = par.ma0*Nc*(1 + par.ks*(1 - pic/piref));       % corrected mass flow, kg/s
c.ma  = mc*(par.p1/par.pref)/sqrt(par.T1/par.Tref);    % actual air flow, kg/s
c.eta = par.eta_c0*(1 - 0.6*(Nc-1)^2 - 0.8*(1-pic/piref)^2);
c.eta = max(c.eta, 0.5);
c.h1  = gt_mix(Pr,'h',par.T1,0);
s1    = gt_mix(Pr,'s0',par.T1,0);
T2s   = gt_mix(Pr,'T_s0', s1 + Pr.R_air*log(pic), 0);  % isentropic: s0(T2s)=s0(T1)+R ln(pi)
h2s   = gt_mix(Pr,'h',T2s,0);
c.h2  = c.h1 + (h2s - c.h1)/c.eta;
c.T2  = gt_mix(Pr,'T_h',c.h2,0);
c.W   = c.ma*(c.h2 - c.h1);                            % compressor power, W
c.mc  = mc; c.Nc = Nc; c.pi = pic;
c.pi_surge = 1 + (par.pi0-1)*par.surge_k*(mc/par.ma0)^2;
c.SM  = c.pi_surge/pic - 1;                            % surge margin at constant flow
end
