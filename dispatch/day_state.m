function st = day_state(t, day, plant, sysD, soc, soh, Vprev, p)
%DAY_STATE  MDP state at hour t: time of day, PV forecast,
%   substation load, SOC, SOH, bus voltage and tariff band.
st.t = t;
st.hod = mod(t - 1, 24);
st.pvAct = plant.Ppv * day.pvpu(t);
st.pvFc  = max(0, st.pvAct * (1 + day.pvErr(t)));
L = ones(sysD.nb, 1);
k = sysD.cls > 0;
L(k) = day.loadpu(t, sysD.cls(k));
st.loadTot  = sum(sysD.PdPeak .* L) * day.growth;
st.loadNorm = st.loadTot / sysD.PdPeakTot;
st.soc = soc;
st.soh = soh;
st.Eeff = plant.Ebess * soh;
st.Vprev = Vprev;
st.tariff = day.tariff(t);
st.tariffMax = max(p.econ.tariffBands);
end
