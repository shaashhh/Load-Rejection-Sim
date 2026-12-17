%MAKE_PROPERTY_TABLES  Regenerate gt_props.mat from CoolProp (MATLAB -> Python link).
%   Requires Python with CoolProp installed (pip install CoolProp) and MATLAB
%   configured to use it:  pyenv('Version','path/to/python')
%   Builds ideal-gas cp (Cp0mass), sensible enthalpy h and entropy function s0
%   (both referenced to 298.15 K) for dry air and for the stoichiometric
%   products of three fuels.  The simulator only reads the saved .mat file,
%   so the live demonstration never depends on the Python link.
clear;
CP  = py.CoolProp.CoolProp;
T   = (200:5:2400)';  Tr = 298.15;  Ru = 8.314462618;
sp  = {'N2','O2','Ar','CO2','H2O'};
cpn = {'Nitrogen','Oxygen','Argon','CarbonDioxide','Water'};
Mw  = [28.0134 31.9988 39.948 44.0095 18.01528];
cps = zeros(numel(T), 5);
for k = 1:5
    for i = 1:numel(T)
        cps(i,k) = CP.PropsSI('Cp0mass', 'T', T(i), 'Dmass', 1e-4, cpn{k});
    end
end
airx = [0.78084 0.20946 0.00970 0 0];
[cp_air, h_air, s0_air, R_air, M_air] = mixprops(airx, cps, Mw, T, Tr, Ru);
xH2  = [0 0.3 1];  phiLBO = [0.20 0.16 0.10];
fuelNames = {'Natural gas (CH4)', '30% H2 blend (vol)', 'Hydrogen (H2)'};
h_prod = zeros(numel(T),3); s0_prod = h_prod; cp_prod = h_prod;
R_prod = zeros(1,3); LHV = R_prod; exch = R_prod; AFRst = R_prod;
for f = 1:3
    xc = 1 - xH2(f); xh = xH2(f);
    o2 = 2*xc + 0.5*xh; nair = o2/airx(2);
    xp = [nair*airx(1), 0, nair*airx(3), xc, 2*xc + xh];
    [cp_prod(:,f), h_prod(:,f), s0_prod(:,f), R_prod(f)] = mixprops(xp, cps, Mw, T, Tr, Ru);
    mfuel = xc*16.0425 + xh*2.01588;                      % g per mol fuel
    LHV(f)  = (xc*802.3e3 + xh*241.8e3)/(mfuel/1000);     % J/kg
    exch(f) = (xc*831.65e3 + xh*236.09e3)/(mfuel/1000);   % J/kg (Szargut standard chemical exergy)
    AFRst(f) = nair*M_air/mfuel;
end
source = 'CoolProp ideal-gas Cp0mass';
save(fullfile(fileparts(mfilename('fullpath')), 'gt_props.mat'), 'T', 'h_air', 's0_air', 'cp_air', 'R_air', ...
     'h_prod', 's0_prod', 'cp_prod', 'R_prod', 'LHV', 'exch', 'AFRst', 'phiLBO', 'fuelNames', 'source');
fprintf('Saved gt_props.mat  (cp_air at 300 K = %.1f J/kg K)\n', interp1(T, cp_air, 300));

function [cp, h, s0, R, Mm] = mixprops(x, cps, Mw, T, Tr, Ru)
x  = x/sum(x);  Mm = sum(x.*Mw);  w = x.*Mw/Mm;
cp = cps*w(:);
h  = cumtrapz(T, cp);      h  = h  - interp1(T, h,  Tr);
s0 = cumtrapz(T, cp./T);   s0 = s0 - interp1(T, s0, Tr);
R  = Ru/Mm*1000;
end
