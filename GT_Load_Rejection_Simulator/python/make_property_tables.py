"""Builds ideal-gas property tables (cp, h, s0) for air and for the stoichiometric
combustion products of three fuels using CoolProp, and saves them as gt_props.mat
for the MATLAB model. Mirrors matlab/make_property_tables.m."""
import sys, numpy as np, scipy.io as sio, CoolProp.CoolProp as CP

out = sys.argv[1]
T = np.arange(200.0, 2405.0, 5.0)          # K
T0 = 298.15                                 # reference temperature for h and s0
M = dict(N2=28.0134, O2=31.9988, Ar=39.948, CO2=44.0095, H2O=18.01528)   # g/mol
CPN = dict(N2='Nitrogen', O2='Oxygen', Ar='Argon', CO2='CarbonDioxide', H2O='Water')
Ru = 8.314462618

def cp0(sp):   # ideal-gas cp, J/(kg K), evaluated at very low density
    return np.array([CP.PropsSI('Cp0mass', 'T', t, 'Dmass', 1e-4, CPN[sp]) for t in T])
cps = {k: cp0(k) for k in M}

def mix(molefrac):
    n = sum(molefrac.values())
    x = {k: v / n for k, v in molefrac.items()}
    Mm = sum(x[k] * M[k] for k in x)
    w = {k: x[k] * M[k] / Mm for k in x}
    cp = sum(w[k] * cps[k] for k in w)
    # integrate h = int cp dT and s0 = int cp/T dT from T0
    h = np.concatenate([[0], np.cumsum(0.5 * (cp[1:] + cp[:-1]) * np.diff(T))])
    s = np.concatenate([[0], np.cumsum(0.5 * (cp[1:] / T[1:] + cp[:-1] / T[:-1]) * np.diff(T))])
    h -= np.interp(T0, T, h); s -= np.interp(T0, T, s)
    return cp, h, s, Ru / Mm * 1000.0, Mm

air_x = dict(N2=0.78084, O2=0.20946, Ar=0.00970)
cp_a, h_a, s_a, R_a, M_a = mix(air_x)

# fuels: mole fraction of H2 in a CH4/H2 blend
fuels = [('Natural gas (CH4)', 0.0), ('30% H2 blend (vol)', 0.3), ('Hydrogen (H2)', 1.0)]
LHVm = dict(CH4=802.3e3, H2=241.8e3)       # J/mol, lower heating value
EXm = dict(CH4=831.65e3, H2=236.09e3)      # J/mol, standard chemical exergy (Szargut)
MF = dict(CH4=16.0425, H2=2.01588)
phiLBO = [0.20, 0.16, 0.10]                # primary-zone lean blow-out equivalence ratio (model assumption)
names, hp, sp, cpp, Rp, LHV, EXCH, AFR = [], [], [], [], [], [], [], []
for (name, xh2) in fuels:
    xc = 1 - xh2
    o2 = 2 * xc + 0.5 * xh2                 # mol O2 per mol fuel
    nair = o2 / air_x['O2']
    prod = dict(CO2=xc, H2O=2 * xc + xh2, N2=nair * air_x['N2'], Ar=nair * air_x['Ar'])
    if xc == 0: prod.pop('CO2')
    cp_p, h_p, s_p, R_p, _ = mix(prod)
    mfuel = xc * MF['CH4'] + xh2 * MF['H2']
    names.append(name); hp.append(h_p); sp.append(s_p); cpp.append(cp_p); Rp.append(R_p)
    LHV.append((xc * LHVm['CH4'] + xh2 * LHVm['H2']) / (mfuel / 1000))
    EXCH.append((xc * EXm['CH4'] + xh2 * EXm['H2']) / (mfuel / 1000))
    AFR.append(nair * M_a / mfuel)
    print(f"{name:22s} LHV={LHV[-1]/1e6:7.2f} MJ/kg  ex_ch/LHV={EXCH[-1]/LHV[-1]:.3f}  AFRst={AFR[-1]:6.2f}  Rp={R_p:6.1f}")
print('R_air', R_a, 'cp_air(300K)', np.interp(300, T, cp_a), 'cp_air(1400K)', np.interp(1400, T, cp_a))

sio.savemat(out, dict(T=T.reshape(-1, 1), h_air=h_a.reshape(-1, 1), s0_air=s_a.reshape(-1, 1),
                      cp_air=cp_a.reshape(-1, 1), R_air=R_a,
                      h_prod=np.array(hp).T, s0_prod=np.array(sp).T, cp_prod=np.array(cpp).T,
                      R_prod=np.array(Rp).reshape(1, -1), LHV=np.array(LHV).reshape(1, -1),
                      exch=np.array(EXCH).reshape(1, -1), AFRst=np.array(AFR).reshape(1, -1),
                      phiLBO=np.array(phiLBO).reshape(1, -1),
                      fuelNames=np.array(names, dtype=object).reshape(1, -1),
                      source='CoolProp ' + CP.get_global_param_string('version') + ' ideal-gas Cp0mass'),
            do_compression=True)
