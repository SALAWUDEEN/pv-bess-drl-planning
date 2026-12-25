function soc = soc_update(soc, a, plant, soh, p)
%SOC_UPDATE  SOC_{t+1} = SOC_t + (eta_c P_ch - P_dis / eta_d) dt / (E_bess SOH)
if ~plant.hasBess, return; end
Eeff = plant.Ebess * soh;
if a >= 0
    soc = soc - a * p.dt / (p.bess.etaD * Eeff);
else
    soc = soc - a * p.bess.etaC * p.dt / Eeff;
end
soc = min(max(soc, p.bess.socMin), p.bess.socMax);
end
