function [aMin, aMax] = bess_limits(plant, soc, soh, p)
%BESS_LIMITS  Feasible BESS power this hour (a > 0 discharge, a < 0 charge), MW.
%   0 <= P_ch, P_dis <= P_bess and SOC_min <= SOC <= SOC_max with usable
%   energy E_bess * SOH.
if ~plant.hasBess, aMin = 0; aMax = 0; return; end
Eeff = plant.Ebess * soh;
aMax = min(plant.Pbess, max(0, (soc - p.bess.socMin) * Eeff * p.bess.etaD / p.dt));
aMin = -min(plant.Pbess, max(0, (p.bess.socMax - soc) * Eeff / (p.bess.etaC * p.dt)));
end
