function [hc, V] = eval_hour(sysD, plant, Pd, Qd, pvpu, a, tariff, p, V0)
%EVAL_HOUR  Network outcome and cost of one hour for BESS action a (MW, +discharge).
%   Cost terms:
%     energy  c_e,t * P_grid,t * dt          (P_grid = import at the grid source)
%     loss    c_loss * P_loss,t * dt
%     voltage lambda_v * sum_i max(0, |V_i - 1| - 0.05)
%     degr.   c_deg * (P_ch + P_dis) * dt
%   hc.cost is the decision cost (degradation included only if degAware);
%   hc.costTrue always includes degradation.
if nargin < 9, V0 = []; end
pl = plant_hour(plant, pvpu, a, p);
res = solve_hour(sysD, Pd, Qd, pl, V0);
V = res.V;
nm = numel(sysD.mon);
hc.conv = res.converged;
if hc.conv
    Vm = res.Vm(sysD.mon);
    hc.Pgrid   = res.Pconv;
    hc.loss    = res.lossMW;
    hc.VDI     = sum((Vm - 1).^2);
    hc.nViol   = sum(Vm < p.vmin - 1e-6 | Vm > p.vmax + 1e-6);
    hc.violMag = sum(max(0, Vm - p.vmax) + max(0, p.vmin - Vm));
    lo = res.loading(sysD.monBr);
    hc.nOver   = sum(lo > 1 + 1e-6);
    hc.maxLoad = max(lo);
    hc.Vmin    = min(Vm);
    hc.Vmax    = max(Vm);
    if plant.has, hc.Vplant = res.Vm(plant.bus); else, hc.Vplant = NaN; end
else
    Pinj = 0; if ~isempty(pl), Pinj = pl.P; end
    hc.Pgrid = sum(Pd) - Pinj;  hc.loss = 0;
    hc.VDI = 0.25 * nm;  hc.nViol = nm;  hc.violMag = 0.5 * nm;
    hc.nOver = 0;  hc.maxLoad = NaN;  hc.Vmin = NaN;  hc.Vmax = NaN;  hc.Vplant = NaN;
end
hc.energyC = tariff * hc.Pgrid * p.dt;
hc.lossC   = p.econ.cLoss * hc.loss * p.dt;
hc.voltC   = p.econ.lambdaV * hc.violMag;
hc.degC    = plant.cdeg * abs(a) * p.dt * plant.hasBess;
hc.costTrue = hc.energyC + hc.lossC + hc.voltC + hc.degC;
hc.cost     = hc.energyC + hc.lossC + hc.voltC + plant.degAware * hc.degC;
end
