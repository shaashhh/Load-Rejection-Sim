function par = gt_params()
%GT_PARAMS  Default parameters for the transient gas turbine load rejection simulator.
%   par = gt_params() returns a struct. Machine (design) constants are fixed;
%   "user" inputs are the ones exposed as live controls in gt_app.

% ---------------- Machine design point (ISO 15 degC, 1.01325 bar, natural gas)
par.Tref    = 288.15;     % K, ISO ambient temperature
par.pref    = 101325;     % Pa, ISO ambient pressure
par.pi0     = 12.0;       % -, design compressor pressure ratio
par.ma0     = 80.0;       % kg/s, design air mass flow
par.eta_c0  = 0.86;       % -, design compressor isentropic efficiency
par.eta_t0  = 0.89;       % -, design turbine isentropic efficiency
par.TIT0    = 1400;       % K, design turbine inlet temperature
par.TITmax  = 1450;       % K, firing temperature limit (caps achievable load)
par.dp_comb = 0.04;       % -, fractional combustor pressure loss
par.dp_exh  = 0.03;       % -, exhaust back-pressure above ambient (fraction)
par.V3      = 4.0;        % m^3, lumped compressor-delivery + combustor volume
par.loss_frac = 0.01;     % -, bearing/windage/generator losses at rated speed
par.ks      = 0.30;       % -, compressor speed-line slope (flow vs pressure ratio)
par.surge_k = 1.20;       % -, surge line height factor (gives ~18% design surge margin)
par.pz_frac = 0.25;       % -, fraction of air entering the primary (flame) zone
par.f_grid  = 50;         % Hz, grid frequency (3000 rpm, 2-pole generator)

% ---------------- Control system
par.tau_v   = 0.05;       % s, fuel valve positioner time constant
par.tau_fs  = 0.25;       % s, gas fuel system / manifold time constant (Rowen uses 0.4 s)
par.rate_up = 1.0;        % pu/s, maximum fuel valve opening rate
par.Wmax    = 1.5;        % pu, maximum fuel demand
par.Ntrip   = 1.10;       % pu, overspeed trip setting
par.reset_ref = true;     % on breaker opening, reset load reference to the load still connected

% ---------------- User (live) inputs
par.fuel      = 1;        % 1 natural gas, 2 30% H2 blend, 3 hydrogen
par.T1        = 288.15;   % K, ambient temperature
par.p1        = 101325;   % Pa, ambient pressure
par.load_frac = 1.00;     % -, initial electrical load / ISO rated power
par.rej_frac  = 1.00;     % -, fraction of load rejected (1 = full load rejection)
par.H         = 5.0;      % s, inertia constant of turbine + generator train
par.droop     = 0.04;     % -, governor speed droop
par.rate_dn   = 2.0;      % pu/s, maximum fuel valve closing rate
par.Wmin      = 0.18;     % pu, minimum fuel limit (fraction of rated heat input)

% ---------------- Simulation
par.t0   = 1.0;           % s, instant the generator breaker opens
par.tend = 20.0;          % s, end of simulation
par.reltol = 1e-5;        % -, ODE relative tolerance
end
