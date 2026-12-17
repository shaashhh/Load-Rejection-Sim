function Pr = gt_props_load(k)
%GT_PROPS_LOAD  Load the CoolProp-generated property tables and select fuel k.
%   Tables are built once by make_property_tables.m (CoolProp) and stored in
%   gt_props.mat so that a live demonstration never depends on a Python link.
persistent D
if isempty(D)
    D = load(fullfile(fileparts(mfilename('fullpath')), 'gt_props.mat'));
end
Pr.T      = D.T(:);
Pr.h_air  = D.h_air(:);   Pr.s0_air = D.s0_air(:);  Pr.cp_air = D.cp_air(:);
Pr.R_air  = double(D.R_air);
Pr.h_p    = D.h_prod(:,k); Pr.s0_p  = D.s0_prod(:,k); Pr.cp_p = D.cp_prod(:,k);
Pr.R_p    = double(D.R_prod(k));
Pr.LHV    = double(D.LHV(k));      % J/kg
Pr.exch   = double(D.exch(k));     % J/kg, fuel chemical exergy
Pr.AFRst  = double(D.AFRst(k));    % -, stoichiometric air-fuel ratio
Pr.phiLBO = double(D.phiLBO(k));   % -, primary-zone lean blow-out limit
names = D.fuelNames;
if iscell(names), Pr.name = strtrim(char(names{k})); else, Pr.name = strtrim(names(k,:)); end
Pr.k = k;
Pr.dT = Pr.T(2) - Pr.T(1);  Pr.nT = numel(Pr.T);   % uniform grid used by gt_mix
end
