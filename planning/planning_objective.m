function [F, det] = planning_objective(x, ctx)
%PLANNING_OBJECTIVE  Planning objective:
%   F = w1*C_annual + w2*E_loss + w3*V_dev + w4*dATC   (each term normalised)
%   C_annual = annualised capital + O&M + battery degradation/replacement cost
%              (degradation only when ctx.degAware) - avoided energy and loss
%              cost vs. the no-PV-BESS network, / annualised budget
%   E_loss   = annual loss energy / baseline;   V_dev = annual VDI / baseline
%   dATC     = 1 - (ATC - ATC_base) / max(ATC_base, floor)   (lower is better)
%   Constraint violations (budget, E/P ratio, extra voltage-violation hours,
%   thermal overloads, divergence) are added as penalties.
%   x = [bus index into ctx.cand, PV MWp, BESS MW, BESS MWh]
p = ctx.p;
design = decode_design(x, ctx.cand);
met = planning_eval(design, ctx);
pl = met.plant;
capex = p.pv.capex * pl.Ppv + p.bess.capexP * pl.Pbess + p.bess.capexE * pl.Ebess;
om = p.pv.omPerMW * pl.Ppv + p.bess.omPerMW * pl.Pbess + p.bess.omPerMWh * pl.Ebess;
degAnnual = met.degC + met.calC;
b = ctx.base;
% avoided cost of grid energy and losses against the no-PV-BESS network (R_y in Sec. 3.7)
savings = (b.energyC + b.lossC) - (met.energyC + met.lossC);
Cann = capex * crf(p.econ.r, p.econ.Y) + om + ctx.degAware * degAnnual - savings;
T = [Cann / ctx.Cref, ...
     met.Eloss / b.Eloss, ...
     met.VDI / max(b.VDI, eps), ...
     1 - (met.ATC - b.ATC) / max(b.ATC, p.atc.floorMW)];
F0 = ctx.w * T(:);
pen = max(0, capex - p.econ.budget) / p.econ.budget;
if pl.hasBess
    ep = pl.Ebess / pl.Pbess;
    pen = pen + max(0, p.bess.minEP - ep) / p.bess.minEP + max(0, ep - p.bess.maxEP) / p.bess.maxEP;
end
if pl.Ppv > 0.5 && p.req.powerFrac > 0        % storage requirement for the PV plant
    pen = pen + max(0, p.req.powerFrac * pl.Ppv - pl.Pbess) / (p.req.powerFrac * pl.Ppv);
end
pen = pen + max(0, met.violH - b.violH) / max(b.violH, 24) ...
          + max(0, met.overH - b.overH) / 24 + 10 * met.nonconv;
F = F0 + p.pso.penalty * pen;
if nargout > 1
    det = struct('design', design, 'F', F, 'F0', F0, 'terms', T, 'penalty', pen, ...
        'capex', capex, 'om', om, 'Cann', Cann, 'degAnnual', degAnnual, 'met', met);
end
end
