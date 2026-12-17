function out = gt_mix(Pr, what, a, y)
%GT_MIX  Ideal-gas mixture properties of air + stoichiometric products.
%   y is the mass fraction of stoichiometric products in the gas (0 = air).
%   what: 'h'(T)  's0'(T)  'cp'(T)  'u'(T)  'R'  'T_h'(h)  'T_s0'(s0)  'T_u'(u)
%   h, u, s0 are sensible values referenced to 298.15 K (J/kg, J/kg/K).
%   Uses direct indexing on the uniform 5 K CoolProp grid (fast enough for a
%   live GUI) and Newton iteration for the inverse functions.
y = min(max(y, 0), 1);
switch what
    case 'h',   out = tab(Pr, a, (1-y)*Pr.h_air + y*Pr.h_p);
    case 's0',  out = tab(Pr, a, (1-y)*Pr.s0_air + y*Pr.s0_p);
    case 'cp',  out = tab(Pr, a, (1-y)*Pr.cp_air + y*Pr.cp_p);
    case 'R',   out = (1-y)*Pr.R_air + y*Pr.R_p;
    case 'u',   out = tab(Pr, a, (1-y)*Pr.h_air + y*Pr.h_p) - ((1-y)*Pr.R_air + y*Pr.R_p)*a;
    case 'T_h'
        hv = (1-y)*Pr.h_air + y*Pr.h_p; cv = (1-y)*Pr.cp_air + y*Pr.cp_p;
        T = 298.15 + a/1100;
        for it = 1:5, T = T + (a - tab(Pr,T,hv))./tab(Pr,T,cv); end
        out = T;
    case 'T_s0'
        sv = (1-y)*Pr.s0_air + y*Pr.s0_p; cv = (1-y)*Pr.cp_air + y*Pr.cp_p;
        T = 298.15*exp(a/1100);
        for it = 1:5, T = T.*exp((a - tab(Pr,T,sv))./tab(Pr,T,cv)); end
        out = T;
    case 'T_u'
        R = (1-y)*Pr.R_air + y*Pr.R_p;
        hv = (1-y)*Pr.h_air + y*Pr.h_p; cv = (1-y)*Pr.cp_air + y*Pr.cp_p - R;
        T = 298.15 + (a + R*298.15)/850;
        for it = 1:6, T = T + (a - (tab(Pr,T,hv) - R*T))./tab(Pr,T,cv); end
        out = T;
    otherwise, error('gt_mix: unknown property %s', what);
end
end
function v = tab(Pr, T, arr)
% linear interpolation / extrapolation on the uniform temperature grid
u = (T - Pr.T(1))/Pr.dT;
i = min(max(floor(u), 0), Pr.nT - 2);
f = u - i;
v = arr(i+1).*(1-f) + arr(i+2).*f;
v = reshape(v, size(T));
end
