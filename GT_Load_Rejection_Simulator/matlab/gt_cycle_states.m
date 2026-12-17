function S = gt_cycle_states(ts, i, par, Pr)
%GT_CYCLE_STATES  States 1-4 (T, p, s, v) at sample i for T-s and P-v diagrams.
%   Entropy is relative to ambient air (state 1 of the ISO cycle).
y  = ts.y(i);
p4 = par.p1*(1+par.dp_exh);
T  = [par.T1, ts.T2(i), ts.T3(i), ts.T4(i)];
p  = [par.p1, ts.p2(i), ts.p3(i), p4];
yy = [0 0 y y];
sref = gt_mix(Pr,'s0',par.Tref,0);
s = zeros(1,4); v = s;
for k = 1:4
    R = gt_mix(Pr,'R',[],yy(k));
    s(k) = gt_mix(Pr,'s0',T(k),yy(k)) - R*log(p(k)/par.pref) - sref;
    v(k) = R*T(k)/p(k);
end
S.T = T; S.p = p; S.s = s; S.v = v; S.y = yy; S.t = ts.t(i); S.N = ts.N(i);
% process paths (8 points each) for plotting
S.path = gt_cycle_paths(S, Pr, par);
end
function P = gt_cycle_paths(S, Pr, par)
m = 25; sref = gt_mix(Pr,'s0',par.Tref,0);
seg = [1 2; 2 3; 3 4; 4 1];
P.T = []; P.s = []; P.p = []; P.v = [];
for k = 1:4
    a = seg(k,1); b = seg(k,2); f = linspace(0,1,m);
    if k == 1 || k == 3            % compression/expansion: polytropic (log-linear) path
        Tp = exp(log(S.T(a)) + f*(log(S.T(b))-log(S.T(a))));
        pp = exp(log(S.p(a)) + f*(log(S.p(b))-log(S.p(a))));
    else                           % heat addition/rejection: near-isobaric, linear in p
        Tp = S.T(a) + f*(S.T(b)-S.T(a));
        pp = S.p(a) + f*(S.p(b)-S.p(a));
    end
    yp = S.y(a) + f*(S.y(b)-S.y(a));
    sp = zeros(1,m); vp = sp;
    for j = 1:m
        R = gt_mix(Pr,'R',[],yp(j));
        sp(j) = gt_mix(Pr,'s0',Tp(j),yp(j)) - R*log(pp(j)/par.pref) - sref;
        vp(j) = R*Tp(j)/pp(j);
    end
    P.T = [P.T Tp]; P.s = [P.s sp]; P.p = [P.p pp]; P.v = [P.v vp];
end
end
