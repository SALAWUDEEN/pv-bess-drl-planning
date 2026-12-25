function a = policy_rule(st, plant, p)
%POLICY_RULE  Rule-based benchmark:
%   (i)  charge in high-PV hours (from PV) and in off-peak tariff hours up to a target SOC;
%   (ii) discharge in the evening peak, spreading the stored energy over the
%        remaining peak hours, or whenever the plant-bus voltage is low.
Pb = plant.Pbess;
if ismember(st.hod, p.econ.peakHours) || st.Vprev < p.rule.vLow
    remPeak = max(sum(p.econ.peakHours >= st.hod), 1);
    Eavail = max(0, (st.soc - p.bess.socMin) * st.Eeff * p.bess.etaD);
    a = min(Pb, Eavail / (remPeak * p.dt));
elseif plant.Ppv > 0 && st.pvFc > p.rule.pvFrac * plant.Ppv
    a = -min(Pb, st.pvFc);
elseif ismember(st.hod, p.econ.offPeakHours) && st.soc < p.rule.socNight
    a = -min(Pb, (p.rule.socNight - st.soc) * st.Eeff / (p.bess.etaC * p.dt));
else
    a = 0;
end
end
