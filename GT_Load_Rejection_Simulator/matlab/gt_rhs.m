function dx = gt_rhs(t, x, par, Pr, flags)
%GT_RHS  Time derivatives: shaft, unsteady mass/energy/species balances, fuel valve.
a  = gt_algebra(t, x, par, Pr, flags);
dN   = (a.Pnet - a.Pload)/(2*par.H*par.Prated*max(x(1),0.05));   % J*w*dw/dt = P_net - P_load
dm3  = a.ma + a.mf - a.mt;                                         % mass balance
dU3  = a.ma*a.h2 + a.mf*Pr.LHV - a.mt*a.h3;                        % first law, unsteady open system
dmF3 = a.mf - a.mt*a.z;                                            % fuel-derived mass balance
dWf  = min(max((a.Wd - x(5))/par.tau_v, -par.rate_dn), par.rate_up);  % rate-limited valve
dWfs = (x(5) - x(6))/par.tau_fs;                                  % fuel manifold lag
dx = [dN; dm3; dU3; dmF3; dWf; dWfs];
end
