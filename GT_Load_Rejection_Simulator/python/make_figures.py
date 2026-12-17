"""Report/poster figures from the Octave-run MATLAB model outputs (data/*.mat)."""
import sys, numpy as np, scipy.io as sio, matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch, Rectangle, Polygon
D = sys.argv[1]; OUT = sys.argv[2]
SC = sio.loadmat(f'{D}/scenarios.mat', simplify_cells=True)['out']
SW = sio.loadmat(f'{D}/sweeps.mat', simplify_cells=True)['S']
VA = sio.loadmat(f'{D}/validation.mat', simplify_cells=True)
B1, B2, B3, B4, B5, B6, B7, B8 = '#257de0', '#f47230', '#00b894', '#f2a600', '#ee7fac', '#008a17', '#6a4ce2', '#ec4647'
TXT, TX2, GRID = '#191919', '#666666', '#e3e3e3'
plt.rcParams.update({'font.family': 'DejaVu Sans', 'font.size': 10, 'axes.edgecolor': '#999999',
    'axes.labelcolor': TXT, 'xtick.color': TX2, 'ytick.color': TX2, 'axes.grid': True, 'grid.color': GRID,
    'grid.linewidth': 0.6, 'axes.spines.top': False, 'axes.spines.right': False, 'lines.linewidth': 2,
    'legend.frameon': False, 'legend.fontsize': 9, 'axes.titleweight': 'bold', 'axes.titlesize': 11,
    'axes.titlecolor': TXT, 'savefig.dpi': 300, 'savefig.bbox': 'tight'})
base = SC['s1']; ts = base['ts']; par = base['par']; t0 = par['t0']
tt = ts['t'] - t0
def save(fig, name): fig.savefig(f'{OUT}/{name}.png'); plt.close(fig)
def lab(ax, s): ax.text(-0.12, 1.04, s, transform=ax.transAxes, fontweight='bold', fontsize=12, color=TXT)

# ---------- F1 schematic with control volume
fig, ax = plt.subplots(figsize=(9, 4.6)); ax.set_xlim(0, 10); ax.set_ylim(0, 5.6); ax.axis('off'); ax.grid(False)
ax.add_patch(Polygon([[1.2,1.6],[1.2,3.4],[2.6,2.9],[2.6,2.1]], closed=True, fc='#dbe9fa', ec=B1, lw=1.5))
ax.text(1.9, 2.5, 'C', ha='center', va='center', fontsize=16, fontweight='bold', color=B1)
ax.add_patch(FancyBboxPatch((3.5,2.0),1.6,1.0, boxstyle='round,pad=0.05', fc='#fde3d6', ec=B2, lw=1.5))
ax.text(4.3, 2.5, 'Combustor\nvolume V₃', ha='center', va='center', fontsize=9)
ax.add_patch(Polygon([[6.0,2.1],[6.0,2.9],[7.4,3.4],[7.4,1.6]], closed=True, fc='#fde3d6', ec=B2, lw=1.5))
ax.text(6.7, 2.5, 'T', ha='center', va='center', fontsize=16, fontweight='bold', color=B2)
ax.add_patch(FancyBboxPatch((8.3,2.05),1.2,0.9, boxstyle='round,pad=0.05', fc='#e8e8e8', ec='#666', lw=1.5))
ax.text(8.9, 2.5, 'Gen.', ha='center', va='center', fontsize=10)
ax.plot([1.2,9.5],[1.2,1.2], color='#666', lw=3); ax.text(5.3, 0.9, 'Single shaft, J ω dω/dt = Ẇ_T − Ẇ_C − Ẇ_loss − P_load', ha='center', fontsize=9, color=TX2)
for x in [1.9, 6.7, 8.9]: ax.plot([x,x],[1.2,1.6 if x<8 else 2.0], color='#666', lw=2)
def arr(x1,y1,x2,y2,c=TXT): ax.add_patch(FancyArrowPatch((x1,y1),(x2,y2), arrowstyle='-|>', mutation_scale=12, lw=1.5, color=c))
arr(0.3,2.5,1.2,2.5); arr(2.6,2.5,3.45,2.5); arr(5.15,2.5,6.0,2.5); arr(7.4,2.5,7.9,3.6)
arr(4.3,4.2,4.3,3.05,B2); ax.text(4.35,4.3,'Fuel ṁ_f (LHV)\nfrom rate-limited valve', fontsize=8.5, color=B2, va='bottom', ha='center')
ax.text(8.0,3.7,'Exhaust 4', fontsize=9)
for (x,y,s) in [(0.55,2.65,'1'),(3.0,2.65,'2'),(5.55,2.65,'3')]:
    ax.text(x,y,s, fontsize=11, fontweight='bold', ha='center', bbox=dict(boxstyle='circle,pad=0.15', fc='white', ec=TXT, lw=0.8))
ax.add_patch(Rectangle((3.3,1.85),2.0,1.35, fill=False, ls='--', ec=B7, lw=1.3))
ax.text(3.3,1.65,'Control volume: unsteady mass,\nenergy and species balance', fontsize=8, color=B7, va='top')
ax.add_patch(Rectangle((0.15,0.55),9.55,4.9, fill=False, ls=':', ec='#999', lw=1))
ax.text(0.25,5.25,'System boundary (ambient T₁, p₁ is the dead state)', fontsize=8, color=TX2)
ax.text(8.9,3.2,'Breaker opens\nat t₀ → P_load ↓', fontsize=8, color=B8, ha='center', va='bottom')
save(fig, 'f01_schematic')

# ---------- F2 flowchart
fig, ax = plt.subplots(figsize=(8.2, 9.2)); ax.set_xlim(0, 10); ax.set_ylim(0, 12); ax.axis('off'); ax.grid(False)
def box(x,y,w,h,t,fc='#eef4fc',ec=B1,fs=8.6):
    ax.add_patch(FancyBboxPatch((x-w/2,y-h/2),w,h, boxstyle='round,pad=0.06', fc=fc, ec=ec, lw=1.2))
    ax.text(x,y,t, ha='center', va='center', fontsize=fs, color=TXT)
steps = [
 (11.3,'Inputs (App sliders): fuel, ambient T₁, load, rejected fraction,\nH, droop, valve closing rate, minimum fuel, trip setting','#f3f3f3','#888'),
 (10.15,'Load CoolProp property tables (gt_props.mat): cp, h, s° of air\nand stoichiometric products on a 5 K grid','#eef4fc',B1),
 (9.0,'Size the machine at ISO design point (gt_design):\nfuel for TIT = 1400 K, Stodola constant K_t, rated power','#eef4fc',B1),
 (7.85,'Initial steady state (gt_init / gt_steady): fzero on p₃ for mass balance,\nfzero on fuel so that P_net = P_load (capped at TIT_max)','#eef4fc',B1),
 (6.6,'Integrate x = [N, m₃, U₃, m_F₃, W_f, W_fs] with ode15s (stiff):\ncompressor map → T₂, ṁ_a;  U₃,m₃ → T₃, p₃;  Stodola → ṁ_t, T₄\nfirst law  dU₃/dt = ṁ_a h₂ + ṁ_f LHV − ṁ_t h₃;  rotor and governor','#fdeee6',B2),
 (5.3,'Event?  N = N_trip  →  fuel cut (trip)\n        φ_pz = φ_LBO  →  flame-out','#fff6dc',B4),
 (4.15,'Post-process: KPIs, exergy rates (T₀ = T₁), surge margin,\ncycle states 1–4 at t₀⁻, peak speed and end → T-s, P-v','#e6f7f2',B3),
 (3.0,'Plots + KPI tiles in the app; time slider scrubs the T-s / P-v cycle','#e6f7f2',B3),
 (1.85,'Validation: first-law closure, hand calculation,\ntolerance study, Rowen-type benchmark','#f1edfc',B7)]
for y,t,fc,ec in steps: box(5,y,8.6,0.95 if '\n' in t else 0.7,t,fc,ec)
for i in range(len(steps)-1):
    ax.add_patch(FancyArrowPatch((5,steps[i][0]-0.5),(5,steps[i+1][0]+0.5), arrowstyle='-|>', mutation_scale=11, lw=1.2, color='#666'))
ax.add_patch(FancyArrowPatch((9.35,5.3),(9.35,6.6), arrowstyle='-|>', mutation_scale=11, lw=1.2, color=B4, connectionstyle='arc3,rad=-0.5'))
ax.text(9.75,5.95,'restart\nwith flag', fontsize=7.5, color='#8a5a00', ha='center')
save(fig, 'f02_flowchart')

# ---------- F3 app layout schematic
fig, ax = plt.subplots(figsize=(9, 5)); ax.set_xlim(0, 18); ax.set_ylim(0, 10); ax.axis('off'); ax.grid(False)
ax.add_patch(Rectangle((0,0),18,10, fc='white', ec='#888'))
ax.add_patch(Rectangle((0.2,0.2),4.6,9.6, fc='#f5f7fa', ec='#aaa'))
ax.text(0.4,9.45,'Controls', fontsize=8, fontweight='bold')
ctr = ['Fuel  [Natural gas ▾]','Ambient temperature','Initial load (% rated)','Load rejected (%)','Inertia constant H',
       'Governor droop','Valve closing rate','Minimum fuel limit','Overspeed trip setting']
for i,c in enumerate(ctr):
    y = 8.9 - i*0.78; ax.text(0.4,y,c, fontsize=7)
    if i: ax.plot([0.5,4.4],[y-0.28,y-0.28], color='#bbb', lw=2); ax.plot(0.5+3.9*(0.3+0.06*i),y-0.28,'o', color=B1, ms=5)
ax.text(0.4,1.6,'☑ Reset load ref.  ☑ Auto re-run', fontsize=6.5)
for i,b in enumerate(['Run','Defaults','Export']): ax.add_patch(Rectangle((0.4+i*1.45,0.85),1.3,0.45, fc='#e0e7f1', ec='#999')); ax.text(1.05+i*1.45,1.07,b, fontsize=7, ha='center', va='center')
ax.text(0.4,0.45,'Cycle snapshot time ──●────', fontsize=6.8)
tiles = ['Peak speed','Time to peak','Status','Min φ / LBO','Load','η_th / η_II','Surge margin','T₄ before/after']
for i,t in enumerate(tiles):
    x = 5.1 + (i%4)*3.2; y = 8.6 if i<4 else 7.5
    ax.add_patch(Rectangle((x,y),3.0,0.95, fc='#fafafa', ec='#bbb')); ax.text(x+0.1,y+0.7,t, fontsize=6.5, color=TX2); ax.text(x+0.1,y+0.2,'value', fontsize=8, fontweight='bold')
for i,t in enumerate(['Speed and power','Temperatures and fuel','T-s and P-v','Map and exergy']):
    ax.add_patch(Rectangle((5.1+i*3.2,6.85),3.0,0.45, fc='#e0e7f1' if i else '#c8d8ee', ec='#aaa')); ax.text(6.6+i*3.2,7.07,t, fontsize=6.5, ha='center', va='center')
for k,(x0,c) in enumerate([(5.2,B1),(11.6,B3)]):
    ax.add_patch(Rectangle((x0,0.4),6.1,6.2, fc='white', ec='#ccc'))
    xx = np.linspace(0,1,50); yy = (1+0.6*np.exp(-((xx-0.15)/0.08)**2)) if k==0 else (0.8-0.5*np.exp(-xx*6))
    ax.plot(x0+0.4+5.3*xx, 1+4.2*(yy-yy.min())/(np.ptp(yy)+1e-9), color=c, lw=2)
save(fig, 'f03_app_layout')

# ---------- F4 baseline transient 2x2
fig, axs = plt.subplots(2, 2, figsize=(10, 7.2)); a = axs.ravel()
a[0].plot(tt, 100*ts['N'], color=B1); a[0].axhline(100*par['Ntrip'], color=B8, ls='--', lw=1.3)
ip = np.argmax(ts['N']); a[0].plot(tt[ip], 100*ts['N'][ip], 'o', color=B1, mec='white', ms=8)
a[0].annotate(f"Peak {100*ts['N'][ip]:.2f} % ({60*50*ts['N'][ip]:.0f} rpm)\nat t = {tt[ip]:.2f} s", (tt[ip],100*ts['N'][ip]), (3,106.5), fontsize=8.5, arrowprops=dict(arrowstyle='-', color=TX2, lw=0.8))
a[0].text(11,110.3,'Overspeed trip 110 %', color=B8, fontsize=8.5)
a[0].annotate('fuel held at minimum limit:\nshaft decelerates', (3.2,101.6),(6,103.2), fontsize=8, color=TX2, arrowprops=dict(arrowstyle='-', color=TX2, lw=0.8))
a[0].set_ylabel('Shaft speed (% of 3000 rpm)'); a[0].set_ylim(99, 111.5); a[0].set_title('Rotor speed'); lab(a[0],'(a)')
a[1].plot(tt, ts['Wt']/1e6, color=B2, label='Turbine $\\dot W_T$'); a[1].plot(tt, ts['Wc']/1e6, color=B1, label='Compressor $\\dot W_C$')
a[1].plot(tt, ts['Pnet']/1e6, color=B3, label='Net shaft $P_{net}$'); a[1].plot(tt, ts['Pload']/1e6, color=TXT, ls='--', lw=1.3, label='Electrical load')
a[1].set_ylabel('Power (MW)'); a[1].set_title('Shaft power balance'); a[1].legend(loc='upper right'); lab(a[1],'(b)')
a[2].plot(tt, ts['T3'], color=B2, label='$T_3$ turbine inlet'); a[2].plot(tt, ts['T4'], color=B7, label='$T_4$ exhaust'); a[2].plot(tt, ts['T2'], color=B1, label='$T_2$ compressor exit')
a[2].set_ylabel('Temperature (K)'); a[2].set_title('Gas-path temperatures'); a[2].legend(loc='upper right'); lab(a[2],'(c)')
a[3].plot(tt, ts['Wd'], color='#999999', ls=':', lw=1.6, label='Governor demand'); a[3].plot(tt, ts['Wf'], color=B1, label='Valve position')
a[3].plot(tt, ts['Wfs'], color=B2, label='Fuel at burners'); a[3].plot(tt, ts['phi_pz'], color=B6, label='Primary-zone φ')
a[3].axhline(base['phiLBO'], color=B6, ls='--', lw=1.1); a[3].text(12, base['phiLBO']-0.07, 'Lean blow-out φ = 0.20', color=B6, fontsize=8.5)
a[3].set_ylabel('Fuel (pu) and φ (–)'); a[3].set_title('Fuel control and flame stability'); a[3].legend(loc='upper right', ncol=2); a[3].set_ylim(0,1.45); lab(a[3],'(d)')
for x in a: x.set_xlim(-1, 19); x.set_xlabel('Time after breaker opening (s)'); x.axvline(0, color='#bbbbbb', lw=0.8)
fig.tight_layout(); save(fig, 'f04_baseline_transient')

# ---------- F5/F6 T-s and P-v
snaps = [('pre','Before rejection (26.4 MW)',B2), ('peak','Peak overspeed (104.4 %)',B7), ('post','New steady state (no load)',B1)]
for kind in ['Ts','Pv']:
    fig, ax = plt.subplots(figsize=(7.2, 5.4))
    for key,lb,c in snaps:
        S = base['snap'][key]; P = S['path']
        if kind=='Ts': X, Y, xs, ys = P['s']/1e3, P['T'], S['s']/1e3, S['T']
        else: X, Y, xs, ys = P['v'], P['p']/1e5, S['v'], S['p']/1e5
        ax.plot(X, Y, color=c, label=lb); ax.plot(xs, ys, 'o', color=c, mec='white', ms=7)
        if key=='pre':
            for j,(x,y) in enumerate(zip(xs,ys)): ax.annotate(str(j+1), (x,y), (6,4), textcoords='offset points', fontweight='bold', fontsize=11)
    if kind=='Ts':
        pre, post = base['snap']['pre'], base['snap']['post']
        ax.annotate('', (post['s'][2]/1e3, post['T'][2]), (pre['s'][2]/1e3, pre['T'][2]), arrowprops=dict(arrowstyle='-|>', color=TX2, lw=1, ls='--'))
        ax.text(0.68, 880, f"TIT falls {pre['T'][2]:.0f} → {post['T'][2]:.0f} K\n(fuel cut to no-load)", fontsize=8.5, color=TX2)
        ax.text(0.02, 1330, f"η_th: {100*ts['eta_th'][int(base['snap']['i0'])-1]:.1f} % → 0 % (all fuel\nnow balances compressor work + losses)", fontsize=8.5, color=TX2)
        ax.set_xlabel('Specific entropy, $s-s_{ref}$ (kJ kg$^{-1}$ K$^{-1}$)'); ax.set_ylabel('Temperature (K)'); ax.set_title('Brayton cycle on the T-s diagram during load rejection')
        ax.legend(loc='upper left', bbox_to_anchor=(0, 0.86))
    else:
        ax.set_xlabel('Specific volume (m$^3$ kg$^{-1}$)'); ax.set_ylabel('Pressure (bar)'); ax.set_title('Brayton cycle on the P-v diagram during load rejection')
        pre, post = base['snap']['pre'], base['snap']['post']
        ax.text(0.9, 9.5, f"Compressor delivery {pre['p'][1]/1e5:.1f} → {post['p'][1]/1e5:.1f} bar:\ncooler gas passes the choked turbine\nnozzles at a lower p₃ (ṁ ∝ p₃/√T₃)", fontsize=8.5, color=TX2)
        ax.legend(loc='upper right')
    save(fig, f'f0{5 if kind=="Ts" else 6}_{kind}')

# ---------- F7 compressor map
fig, ax = plt.subplots(figsize=(7.2, 5.2))
pi0, ma0, ks, sk = par['pi0'], par['ma0'], par['ks'], par['surge_k']
for Nc in [0.95,1.0,1.05,1.10]:
    pr = np.linspace(0.6,1.12,40)*(1+(pi0-1)*Nc**2); mc = ma0*Nc*(1+ks*(1-pr/(1+(pi0-1)*Nc**2)))
    ax.plot(mc, pr, color='#b5b5b5', lw=1); j = np.argmin(abs(pr-6.6)); ax.text(mc[j]+0.3, pr[j], f'N$_c$={Nc:.2f}', fontsize=8, color=TX2)
mcs = np.linspace(60,100,50); ax.plot(mcs, 1+(pi0-1)*sk*(mcs/ma0)**2, color=B8, label='Surge line')
ax.plot(ts['mc'], ts['pic'], color=B1, label='Transient operating path')
ax.plot(ts['mc'][0], ts['pic'][0], 'o', color=B2, mec='white', ms=9, label='Full load (start)')
ax.plot(ts['mc'][ip], ts['pic'][ip], 'D', color=B7, mec='white', ms=8, label='Peak overspeed')
ax.plot(ts['mc'][-1], ts['pic'][-1], 's', color=B1, mec='white', ms=8, label='No-load (end)')
ax.text(60.8, 6.35, f"Minimum surge margin {100*ts['SM'].min():.1f} % (at start):\nrejection moves the compressor AWAY from surge", fontsize=8.5, color=TX2)
ax.set_xlabel('Corrected air mass flow (kg s$^{-1}$)'); ax.set_ylabel('Pressure ratio $p_2/p_1$'); ax.set_xlim(60,100); ax.set_ylim(6,16.2)
ax.set_title('Compressor operating point during load rejection'); ax.legend(loc='upper left')
save(fig, 'f07_map')

# ---------- F8 exergy
i0 = int(base['snap']['i0'])-1; iend = len(tt)-1
def parts(i, N):
    return [ts['Pnet'][i]/1e6, par['Ploss0']*N**2/1e6, ts['Xd_c'][i]/1e6, ts['Xd_cc'][i]/1e6, ts['Xd_t'][i]/1e6, ts['X_exh'][i]/1e6]
names = ['Net shaft power','Mechanical/gen. losses','Compressor destruction','Combustor destruction','Turbine destruction','Exhaust exergy loss']
cols = [B6, '#bbbbbb', B1, B2, B7, B4]
fig, axs = plt.subplots(1, 2, figsize=(10, 4.6), gridspec_kw={'width_ratios':[1,1.5]})
P1 = parts(i0, 1); P2 = parts(iend, ts['N'][-1])
for j,(pa,lb) in enumerate([(P1,'Full load\n(t < t₀)'),(P2,'No load\n(t = 19 s)')]):
    bottom = 0
    for v,c,n in zip(pa,cols,names):
        axs[0].bar(j, v, bottom=bottom, color=c, width=0.55, edgecolor='white', linewidth=1.5, label=n if j==0 else None)
        if v > 4.0: axs[0].text(j, bottom+v/2, f'{v:.1f}', ha='center', va='center', fontsize=8, color='white' if c not in ['#bbbbbb',B4] else TXT)
        bottom += v
    axs[0].text(j, bottom+1, f'{bottom:.1f} MW fuel exergy', ha='center', fontsize=8.5)
axs[0].set_xticks([0,1]); axs[0].set_xticklabels(['Full load\n(before t₀)','No load\n(end of run)']); axs[0].set_ylabel('Exergy rate (MW)')
axs[0].set_title('Where the fuel exergy goes'); axs[0].set_ylim(0, 92); axs[0].legend(fontsize=7.5, loc='upper right'); lab(axs[0],'(a)')
axs[1].plot(tt, ts['Xfuel']/1e6, color=TXT, label='Fuel exergy in'); axs[1].plot(tt, ts['Xd_cc']/1e6, color=B2, label='Combustor destruction')
axs[1].plot(tt, ts['X_exh']/1e6, color=B4, label='Exhaust loss'); axs[1].plot(tt, ts['Pnet']/1e6, color=B6, label='Net shaft power')
axs[1].plot(tt, ts['Xd_t']/1e6, color=B7, lw=1.5, label='Turbine destruction'); axs[1].plot(tt, ts['Xd_c']/1e6, color=B1, lw=1.5, label='Compressor destruction')
axs[1].set_xlim(-1, 19); axs[1].set_xlabel('Time after breaker opening (s)'); axs[1].set_ylabel('Exergy rate (MW)'); axs[1].set_title('Exergy rates through the transient')
axs[1].legend(loc='upper right', ncol=2, fontsize=8); axs[1].set_ylim(-8, 90); lab(axs[1],'(b)')
fig.tight_layout(); save(fig, 'f08_exergy')

# ---------- F9 optimisation map
fig, ax = plt.subplots(figsize=(7.6, 5.2))
rates = SW['rates']; floors = SW['floors']
cl = [B8, B2, B1, B6]
for k,fl in enumerate(floors):
    y = 100*(SW['Npk'][k]-1); fo = SW['flame'][k] > 0
    ax.plot(rates, y, color=cl[k], marker='o', ms=5, label=f'Minimum fuel {fl:.2f} pu' + ('  (flames out)' if fo.all() else '  (flame held)'))
    ax.plot(rates[fo], y[fo], 'x', color=cl[k], ms=9, mew=2)
ax.axhline(10, color=B8, ls='--', lw=1.2); ax.text(5.4, 10.15, 'Overspeed trip (110 %)', color=B8, fontsize=8.5)
ax.axvspan(1.5, 3.0, color='#eaf3e0', zorder=0); ax.text(1.55, 8.6, 'Recommended\nwindow', fontsize=8.5, color=B6)
ax.annotate('Diminishing return: fuel-system lag\nand stored gas energy set a floor of ~3 %', (12, 2.9), (4.4, 6.2), fontsize=8.5, color=TX2, arrowprops=dict(arrowstyle='-', color=TX2, lw=0.8))
ax.set_xscale('log'); ax.set_xticks([0.5,1,2,3,5,8,12]); ax.set_xticklabels(['0.5','1','2','3','5','8','12'])
ax.set_xlabel('Fuel valve closing rate (pu s$^{-1}$, log scale)'); ax.set_ylabel('Peak overspeed (%)'); ax.set_ylim(0, 11)
ax.set_title('Optimisation map: overspeed vs flame-out (× = flame-out)'); ax.legend(loc='lower left', fontsize=8)
save(fig, 'f09_optimisation')

# ---------- F10 sensitivity small multiples
fig, axs = plt.subplots(2, 2, figsize=(10, 7)); a = axs.ravel()
H = SW['sens_H']; a[0].plot(H[:,0], 100*(H[:,1]-1), 'o-', color=B1)
Hc = np.linspace(2,10,100); a[0].plot(Hc, 100*(H[3,1]-1)*5/Hc, ':', color=TX2, lw=1.3, label='∝ 1/H scaling from H = 5 s')
a[0].axhline(10, color=B8, ls='--', lw=1.2); a[0].set_xlabel('Inertia constant H (s)'); a[0].set_ylabel('Peak overspeed (%)'); a[0].set_title('Rotor inertia'); a[0].legend(); lab(a[0],'(a)')
T = SW['sens_T1']; a[1].plot(T[:,0]-273.15, T[:,3], 'o-', color=B2, label='Load before rejection (MW)')
a[1].set_xlabel('Ambient temperature (°C)'); a[1].set_ylabel('Load before rejection (MW)', color=TXT); a[1].set_title('Ambient temperature')
for x,y,o in list(zip(T[:,0]-273.15, T[:,3], T[:,1]))[::2]+[(T[-1,0]-273.15, T[-1,3], T[-1,1])]: a[1].text(x, y+0.25, f'{100*(o-1):.2f} %', fontsize=7.5, ha='center', color=TX2)
a[1].text(1, 23.3, 'Labels: peak overspeed\nAbove ~25 °C the TIT limit\n(1450 K) caps available load', fontsize=8, color=TX2); a[1].set_ylim(22.5, 27.8); lab(a[1],'(b)')
R_ = SW['sens_rej_frac']; L_ = SW['sens_load_frac']
a[2].plot(100*R_[:,0], 100*(R_[:,1]-1), 'o-', color=B7, label='Vary fraction rejected (from 26.4 MW)')
a[2].plot(100*L_[:,0], 100*(L_[:,1]-1), 's-', color=B3, label='Vary initial load (all rejected)')
a[2].set_xlabel('Load step (% of rated)'); a[2].set_ylabel('Peak overspeed (%)'); a[2].set_title('Size of the load step'); a[2].legend(); lab(a[2],'(c)')
F = SW['sens_fuel']; fn = ['Natural gas','30 % H₂ blend','Hydrogen']
x = np.arange(3); w = 0.38
a[3].bar(x-w/2, 100*(F[:,1]-1), w, color=B1, label='Peak overspeed (%)')
a[3].bar(x+w/2, 100*F[:,7], w, color=B6, label='Min primary-zone φ (×100)')
LBO = [0.20,0.16,0.10]
for i in range(3):
    a[3].plot([i+w/2-w/2, i+w/2+w/2],[100*LBO[i]]*2, color=TXT, lw=2)
    a[3].text(i-w/2, 100*(F[i,1]-1)+0.4, f'{100*(F[i,1]-1):.2f}', ha='center', fontsize=8)
    a[3].text(i+w/2, 100*F[i,7]+0.4, f'{F[i,7]:.3f}', ha='center', fontsize=8)
from matplotlib.lines import Line2D
a[3].set_xticks(x); a[3].set_xticklabels(fn); a[3].set_ylim(0, 42); a[3].set_title('Fuel type (same machine, same 26.4 MW)')
h_, l_ = a[3].get_legend_handles_labels(); a[3].legend(h_+[Line2D([0],[0],color=TXT,lw=2)], l_+['Lean blow-out φ (×100)'], loc='upper left', fontsize=8, ncol=2); lab(a[3],'(d)')
fig.tight_layout(); save(fig, 'f10_sensitivity')

# ---------- F11 validation vs Rowen
B = VA['B']; fig, ax = plt.subplots(figsize=(7.4, 4.4))
ax.plot(tt, 100*ts['N'], color=B1, label=f"Thermodynamic model (peak {100*ts['N'].max():.2f} %)")
ax.plot(B['t']-t0, 100*B['N'], color=B2, ls='--', label=f"Rowen-type benchmark (peak {100*B['N_peak']:.2f} %)")
ax.set_xlim(-0.5, 8); ax.set_xlabel('Time after breaker opening (s)'); ax.set_ylabel('Shaft speed (% of rated)')
ax.set_title('Validation: speed response against the Rowen (1983) model'); ax.legend(loc='upper right')
save(fig, 'f11_validation')

# ---------- F12 root-cause energy to peak
k = base['kpi']
vals = [k['E_fuel_to_peak']/1e6, k['dU3_peak']/1e6, k['dKE_peak']/1e6]
fig, ax = plt.subplots(figsize=(7.4, 3.8))
names = ['Fuel energy still burnt\n(t₀ → peak)', 'Energy released from hot gas\nstored in combustor volume', 'Kinetic energy absorbed\nby the rotor (overspeed)']
ax.barh(names[::-1], vals[::-1], color=[B7, B4, B2], height=0.55)
for i,v in enumerate(vals[::-1]): ax.text(v+0.5, i, f'{v:.1f} MJ', va='center', fontsize=9)
ax.set_xlabel('Energy (MJ) between breaker opening and peak speed'); ax.set_xlim(0, 48)
ax.set_title('Where the overspeed energy comes from'); ax.grid(axis='y', visible=False)
save(fig, 'f12_rootcause')

# ---------- F13 scenarios
fig, ax = plt.subplots(figsize=(9.6, 4.6)); cols = [B1, B8, B4, B3, B2, B7]
for j in range(1,7):
    s = SC[f's{j}']; t = s['ts']['t']-t0; N = 100*s['ts']['N']
    lb = s['name'].replace('degC','°C') + (' – flame-out' if s['kpi']['flameout'] else '')
    ax.plot(t, N, color=cols[j-1], label=lb, lw=2 if j==1 else 1.7)
ax.axhline(110, color=B8, ls='--', lw=1.1); ax.text(0.1, 110.25, 'Overspeed trip', color=B8, fontsize=8.5)
ax.set_xlim(-0.5, 10); ax.set_ylim(94, 111.5); ax.set_xlabel('Time after breaker opening (s)'); ax.set_ylabel('Shaft speed (% of rated)')
ax.set_title('Speed response for six operating scenarios'); ax.legend(loc='center left', bbox_to_anchor=(1.01, 0.5), fontsize=8.5)
save(fig, 'f13_scenarios')
print('done')
