function [x, a] = gt_steady(par, Pr, N, Wf)
%GT_STEADY  Steady operating point at speed N with fuel valve Wf (1-D root find on p3).
mf = Wf*par.Q0/Pr.LHV;
p4 = par.p1*(1+par.dp_exh);
    function [r, s] = resid(p3)
        c  = gt_compressor(par, Pr, N, p3/(1-par.dp_comb)/par.p1);
        mt = c.ma + mf;
        y  = mf/mt*(1+Pr.AFRst);
        T3 = gt_mix(Pr,'T_h', (c.ma*c.h2 + mf*Pr.LHV)/mt, y);
        r  = par.Kt*sqrt(max(p3^2-p4^2,0)/T3) - mt;
        s  = struct('T3',T3,'y',y,'mt',mt);
    end
p3 = fzero(@resid, [p4*1.02, par.p1*40]);
[~, s] = resid(p3);
z  = mf/s.mt;
R3 = gt_mix(Pr,'R',[],s.y);
m3 = p3*par.V3/(R3*s.T3);
x  = [N; m3; m3*gt_mix(Pr,'u',s.T3,s.y); m3*z; Wf; Wf];
a  = gt_algebra(0, x, par, Pr, struct('flame',1,'trip',0));
end
