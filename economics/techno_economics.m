function te = techno_economics(plant, ann, annBase, p, mult)
%TECHNO_ECONOMICS  Lifecycle economics of a PV-BESS design:
%   NPC  = C_capital + sum_y [C_O&M,y + C_rep,y + C_energy,y - R_y] / (1+r)^y
%   LCOS = [C_capital,storage + sum_y (C_O&M,y + C_rep,y)/(1+r)^y] / sum_y E_dis,y/(1+r)^y
%   payback = C_capital / annual net savings
%   C_energy,y - R_y is the change in the cost of grid energy and losses against
%   the no-PV-BESS baseline (negative = saving) less any capacity revenue.
%   Battery replacements occur when the SOH model says SOH reaches 80 %, not at a
%   fixed year, priced with the expected decline in battery cost.
%   mult (optional): multipliers battCost, tariff and absolute discount rate r.
if nargin < 5, mult = struct(); end
cb = getm(mult, 'battCost', 1);  ct = getm(mult, 'tariff', 1);  r = getm(mult, 'r', p.econ.r);
Y = p.econ.Y;
capexPV = p.pv.capex * plant.Ppv;
capexS  = cb * (p.bess.capexP * plant.Pbess + p.bess.capexE * plant.Ebess);
capex = capexPV + capexS;
omPV = p.pv.omPerMW * plant.Ppv;
omS  = p.bess.omPerMW * plant.Pbess + p.bess.omPerMWh * plant.Ebess;
dOp = ct * ((ann.energyC + ann.lossC) - (annBase.energyC + annBase.lossC));
savings = -dOp + p.econ.capacityPayment * plant.Pbess;
y = 1:Y;
Crep = zeros(1, Y);
repYears = [];
if plant.hasBess && isfinite(ann.lifeYears)
    k = 1;
    while ceil(k * ann.lifeYears) < Y
        yr = ceil(k * ann.lifeYears);
        repYears(end + 1) = yr; %#ok<AGROW>
        Crep(yr) = Crep(yr) + cb * p.bess.capexE * plant.Ebess * (1 - p.econ.battCostDecline)^yr;
        k = k + 1;
    end
end
disc = (1 + r) .^ -y;
te.capex = capex;  te.capexPV = capexPV;  te.capexStorage = capexS;
te.omAnnual = omPV + omS;
te.annualSavings = savings;
te.NPC = capex + sum((omPV + omS + Crep - savings) .* disc);
te.NPV = -te.NPC;
if plant.hasBess && ann.Edis > 0
    te.LCOS = (capexS + sum((omS + Crep) .* disc)) / sum(ann.Edis * disc);
else
    te.LCOS = NaN;
end
net = savings - omPV - omS;
if net > 0, te.payback = capex / net; else, te.payback = Inf; end
te.lifeYears = ann.lifeYears;
te.replacementYears = repYears;
te.EFC = ann.EFC;
end

function v = getm(s, f, d)
if isfield(s, f), v = s.(f); else, v = d; end
end
