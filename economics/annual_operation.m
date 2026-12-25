function met = annual_operation(sys, plant, days, rep, polMaker, p, peakIdx, peakHour, doATC)
%ANNUAL_OPERATION  Annual network, battery and cost totals of a plant operated by
%   a dispatch policy, from the weighted representative days (each simulated with
%   an AC power flow every hour). Optionally computes ATC at the annual peak hour.
%   polMaker : @(day) -> policy handle @(st) a   (lets DP see the day)
if nargin < 9, doATC = true; end
w = rep.w;
f = {'Eloss', 'VDI', 'violH', 'overH', 'degC', 'energyC', 'lossC', 'voltC', 'Edis', ...
     'throughput', 'fadeCyc', 'fadeCal', 'nonconv', 'costTrueAdj', 'compTime'};
for k = 1:numel(f), met.(f{k}) = 0; end
met.Vmin = Inf;  met.maxLoad = 0;
aPeak = 0;
for k = 1:numel(days)
    tDay = tic;
    pol = polMaker(days{k});
    o = simulate_day(sys, plant, days{k}, pol, p);
    met.compTime = met.compTime + toc(tDay) / numel(days);
    met.Eloss   = met.Eloss   + w(k) * sum(o.loss);
    met.VDI     = met.VDI     + w(k) * sum(o.VDI);
    met.violH   = met.violH   + w(k) * sum(o.nViol);
    met.overH   = met.overH   + w(k) * sum(o.nOver);
    met.degC    = met.degC    + w(k) * sum(o.degC);
    met.energyC = met.energyC + w(k) * sum(o.energyC);
    met.lossC   = met.lossC   + w(k) * sum(o.lossC);
    met.voltC   = met.voltC   + w(k) * sum(o.voltC);
    met.Edis    = met.Edis    + w(k) * o.Edis;
    met.throughput = met.throughput + w(k) * o.throughput;
    met.fadeCyc = met.fadeCyc + w(k) * o.dCyc;
    met.fadeCal = met.fadeCal + w(k) * o.dCal;
    met.costTrueAdj = met.costTrueAdj + w(k) * o.costTrueAdj;
    met.nonconv = met.nonconv + sum(~o.conv);
    met.Vmin = min(met.Vmin, min(o.Vmin));
    met.maxLoad = max(met.maxLoad, max(o.maxLoad));
    if k == peakIdx, aPeak = o.a(peakHour); end
end
met.ATC = NaN;
if doATC
    day = days{peakIdx};
    [Pd, Qd] = hour_loads(sys, day.loadpu(peakHour, :), day.pvpu(peakHour), day.growth);
    met.ATC = compute_atc(sys, Pd, Qd, plant_hour(plant, day.pvpu(peakHour), aPeak, p), p);
end
met.plant = plant;
fade = met.fadeCyc + met.fadeCal;
if plant.hasBess && fade > 0
    met.lifeYears = (1 - p.bess.EOL) / fade;
    met.EFC = met.throughput / (2 * plant.Ebess);
else
    met.lifeYears = Inf;  met.EFC = 0;
end
% calendar ageing as cost (cycle ageing is already priced by c_deg * throughput)
met.calC = plant.Ebess * p.bess.capexE * (1 - p.bess.residFrac) * met.fadeCal / (1 - p.bess.EOL);
end
