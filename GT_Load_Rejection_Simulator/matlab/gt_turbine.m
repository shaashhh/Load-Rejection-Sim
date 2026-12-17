function tb = gt_turbine(par, Pr, N, p3, T3, y, p4)
%GT_TURBINE  Turbine flow (Stodola ellipse law) and expansion work.
tb.m   = par.Kt*sqrt(max(p3^2 - p4^2, 0)/T3);          % kg/s
R3     = gt_mix(Pr,'R',[],y);
tb.h3  = gt_mix(Pr,'h',T3,y);
T4s    = gt_mix(Pr,'T_s0', gt_mix(Pr,'s0',T3,y) - R3*log(max(p3/p4,1)), y);
dhs    = max(tb.h3 - gt_mix(Pr,'h',T4s,y), 1);
vr     = N*sqrt(par.dhs0/dhs);                         % blade-speed ratio relative to design
tb.eta = max(par.eta_t0*(1 - 0.4*(vr-1)^2), 0.5);
tb.h4  = tb.h3 - tb.eta*dhs;
tb.T4  = gt_mix(Pr,'T_h',tb.h4,y);
tb.W   = tb.m*(tb.h3 - tb.h4);                         % turbine power, W
end
