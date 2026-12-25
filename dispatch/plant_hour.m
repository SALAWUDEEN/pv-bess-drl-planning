function pl = plant_hour(plant, pvpu, a, p) %#ok<INUSD>
%PLANT_HOUR  Injection of the PV-BESS plant for one hour.
%   P = PV output + BESS discharge - charge; the shared inverters' remaining MVA
%   gives the reactive capability Qcap = sqrt(S^2 - P^2).
if ~plant.has, pl = []; return; end
P = plant.Ppv * pvpu + a;
pl.bus = plant.bus;
pl.P = P;
pl.Qcap = min(sqrt(max(plant.Scap^2 - P^2, 0)), p.bess.qFrac * plant.Scap);
pl.droop = p.bess.droop;
pl.voltCtrl = plant.voltCtrl;
pl.vset = plant.vset;
end
