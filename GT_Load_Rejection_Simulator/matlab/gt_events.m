function [val, term, dirn] = gt_events(t, x, par, Pr, flags)
%GT_EVENTS  Overspeed trip and primary-zone flame-out detection.
a = gt_algebra(t, x, par, Pr, flags);
v1 = x(1) - par.Ntrip;           if flags.trip,  v1 = -1; end
v2 = a.phi_pz - Pr.phiLBO;       if ~flags.flame, v2 = 1; end
val = [v1; v2]; term = [1; 1]; dirn = [1; -1];
end
