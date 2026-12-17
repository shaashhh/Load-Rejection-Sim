function B = gt_rowen(R)
%GT_ROWEN  Benchmark: Rowen-type simplified heavy-duty gas turbine model
%   (W.I. Rowen, ASME J. Eng. Power, 1983), driven by the SAME governor, valve,
%   fuel system, inertia and load step as the thermodynamic model in R.
%   Turbine torque  Tm = 1.3 (Wf2 - 0.23) + 0.5 (1 - N)   [pu, no-load fuel 0.23]
%   Rotor           2H dN/dt = Tm - Te
par = R.par;
% map our fuel pu (FSNL = Wfnl, rated = 1) onto Rowen's (FSNL = 0.23, rated = 1)
toR = @(w) 0.23 + 0.77*(w - par.Wfnl)/(1 - par.Wfnl);
L0 = par.load0/par.Prated;
% initial fuel in Rowen units that carries L0 at N = 1
WR0 = 0.23 + L0/1.3;
w0  = par.Wfnl + (WR0 - 0.23)*(1 - par.Wfnl)/0.77;     % same fuel in our units
x0 = [1; w0; w0; WR0];
Wa = par.Wset_after;   % same post-rejection load reference as the thermodynamic model                                  % N, valve, manifold, combustor/turbine lag
tau_ct = 0.05;                                           % ECR + ETD lumped (s)
f = @(t,x) rhs(t, x, par, L0, w0, Wa, toR, tau_ct);
opt = odeset('RelTol',1e-6,'MaxStep',0.01);
[t1, x1] = ode45(f, [0 par.t0], x0, opt);
[t2, x2] = ode45(f, [par.t0 par.tend], x1(end,:)', opt);
B.t = [t1; t2(2:end)]; X = [x1; x2(2:end,:)];
B.N = X(:,1); B.Wf = X(:,2); B.Wfs = X(:,3);
B.Tm = 1.3*(X(:,4) - 0.23) + 0.5*(1 - B.N);
[B.N_peak, i] = max(B.N); B.t_peak = B.t(i) - par.t0;
end
function dx = rhs(t, x, par, L0, w0, Wa, toR, tau)
N = x(1);
if t < par.t0, Pe = L0; Wset = w0; else, Pe = L0*(1-par.rej_frac); Wset = Wa; end
if ~par.reset_ref, Wset = w0; end
Wd  = min(max(Wset + (1-N)/par.droop, par.Wmin), par.Wmax);
dWf = min(max((Wd - x(2))/par.tau_v, -par.rate_dn), par.rate_up);
dWs = (x(2) - x(3))/par.tau_fs;
dWc = (toR(x(3)) - x(4))/tau;
Tm  = 1.3*(x(4) - 0.23) + 0.5*(1 - N);
dN  = (Tm - Pe/N)/(2*par.H);
dx = [dN; dWf; dWs; dWc];
end
