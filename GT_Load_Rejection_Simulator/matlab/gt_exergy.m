function ts = gt_exergy(ts, par, Pr)
%GT_EXERGY  Exergy rates (W) along the transient. Dead state = ambient (T1, p1).
%   Gas streams carry physical exergy only; fuel carries its chemical exergy.
T0 = par.T1; p0 = par.p1;
ex = @(T,p,y) (gt_mix(Pr,'h',T,y) - gt_mix(Pr,'h',T0,y)) ...
     - T0*(gt_mix(Pr,'s0',T,y) - gt_mix(Pr,'s0',T0,y) - gt_mix(Pr,'R',[],y).*log(p/p0));
n = numel(ts.t);
ex2 = zeros(n,1); ex3 = ex2; ex4 = ex2; Xcv = ex2;
p4 = p0*(1+par.dp_exh);
for i = 1:n
    ex2(i) = ex(ts.T2(i), ts.p2(i), 0);
    ex3(i) = ex(ts.T3(i), ts.p3(i), ts.y(i));
    ex4(i) = ex(ts.T4(i), p4, ts.y(i));
    % non-flow exergy stored in the combustor volume
    m3 = ts.X(i,2); y = ts.y(i); R3 = gt_mix(Pr,'R',[],y); v3 = R3*ts.T3(i)/ts.p3(i); v0 = R3*T0/p0;
    u3 = gt_mix(Pr,'u',ts.T3(i),y); u0 = gt_mix(Pr,'u',T0,y);
    s3 = gt_mix(Pr,'s0',ts.T3(i),y) - R3*log(ts.p3(i)/p0); s0 = gt_mix(Pr,'s0',T0,y);
    Xcv(i) = m3*((u3-u0) + p0*(v3-v0) - T0*(s3-s0));
end
ts.Xfuel  = ts.mf*Pr.exch;
ts.Xd_c   = ts.Wc - ts.ma.*ex2;                          % compressor destruction
dXcv      = gradient(Xcv, ts.t);
ts.Xd_cc  = ts.Xfuel + ts.ma.*ex2 - ts.mt.*ex3 - dXcv;   % combustor destruction (with storage term)
ts.Xd_t   = ts.mt.*(ex3 - ex4) - ts.Wt;                  % turbine destruction
ts.X_exh  = ts.mt.*ex4;                                  % exergy lost with exhaust
ts.Xcv    = Xcv;
ts.eta_II = ts.Pnet./max(ts.Xfuel, 1);                   % exergetic (second-law) efficiency
end
