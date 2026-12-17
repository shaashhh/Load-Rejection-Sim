function [par, x0, info] = gt_init(par, Pr)
%GT_INIT  Initial steady state carrying the requested electrical load.
par.load0 = par.load_frac*par.Prated;
par.Wf0 = 1; par.Wset_after = 1;                % placeholders needed by gt_algebra
info.limited = false;
Pnet = @(w) local_P(par, Pr, w);
% maximum load at the firing temperature limit
wTmax = fzero(@(w) local_T3(par, Pr, w) - par.TITmax, [0.3 2.5]);
info.Pmax = Pnet(wTmax);
if par.load0 > info.Pmax
    par.load0 = info.Pmax; info.limited = true;
end
par.Wf0 = fzero(@(w) Pnet(w) - par.load0, [0.08 wTmax]);
par.Wfnl = fzero(@(w) Pnet(w), [0.03 1.0]);      % full-speed-no-load fuel
% load reference after breaker opening: fuel that carries the load still connected
Lafter = par.load0*(1 - par.rej_frac);
if Lafter > 0
    par.Wset_after = fzero(@(w) Pnet(w) - Lafter, [par.Wfnl par.Wf0]);
else
    par.Wset_after = par.Wfnl;
end
[x0, a0] = gt_steady(par, Pr, 1, par.Wf0);
info.a0 = a0;
end
function P = local_P(par, Pr, w)
[~, a] = gt_steady(par, Pr, 1, w); P = a.Pnet;
end
function T = local_T3(par, Pr, w)
[~, a] = gt_steady(par, Pr, 1, w); T = a.T3;
end
