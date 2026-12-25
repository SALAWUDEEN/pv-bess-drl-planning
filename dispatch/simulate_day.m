function out = simulate_day(sysD, plant, day, policy, p, init)
%SIMULATE_DAY  Run one day hour by hour with a dispatch policy and an AC power
%   flow at every step. All dispatch methods (rule, DP) are scored here
%   so that they are compared on identical physics.
%   policy : function handle a = policy(st) returning requested BESS MW
%   init   : struct with soc, soh (defaults p.bess.soc0, 1)
if nargin < 6, init = struct(); end
if ~isfield(init, 'soc'), init.soc = p.bess.soc0; end
if ~isfield(init, 'soh'), init.soh = 1; end
T = 24;
soc = init.soc;  soh = init.soh;
V0 = [];  Vprev = 1;
z = zeros(T, 1);
out.a = z; out.aReq = z; out.soc = zeros(T + 1, 1); out.soc(1) = soc;
out.Pgrid = z; out.loss = z; out.VDI = z; out.nViol = z; out.violMag = z;
out.nOver = z; out.maxLoad = z; out.Vmin = z; out.Vplant = z;
out.energyC = z; out.lossC = z; out.voltC = z; out.degC = z; out.cost = z; out.costTrue = z;
out.conv = true(T, 1);
for t = 1:T
    st = day_state(t, day, plant, sysD, soc, soh, Vprev, p);
    if plant.hasBess, aReq = policy(st); else, aReq = 0; end
    [aMin, aMax] = bess_limits(plant, soc, soh, p);
    a = min(max(aReq, aMin), aMax);
    [Pd, Qd] = hour_loads(sysD, day.loadpu(t, :), day.pvpu(t), day.growth);
    [hc, V] = eval_hour(sysD, plant, Pd, Qd, day.pvpu(t), a, day.tariff(t), p, V0);
    if hc.conv, V0 = V; end
    soc = soc_update(soc, a, plant, soh, p);
    out.a(t) = a;  out.aReq(t) = aReq;  out.soc(t + 1) = soc;
    out.Pgrid(t) = hc.Pgrid;  out.loss(t) = hc.loss;  out.VDI(t) = hc.VDI;
    out.nViol(t) = hc.nViol;  out.violMag(t) = hc.violMag;  out.nOver(t) = hc.nOver;
    out.maxLoad(t) = hc.maxLoad;  out.Vmin(t) = hc.Vmin;  out.Vplant(t) = hc.Vplant;
    out.energyC(t) = hc.energyC;  out.lossC(t) = hc.lossC;  out.voltC(t) = hc.voltC;
    out.degC(t) = hc.degC;  out.cost(t) = hc.cost;  out.costTrue(t) = hc.costTrue;
    out.conv(t) = hc.conv;
    if isfinite(hc.Vplant), Vprev = hc.Vplant; end
end
% value of the end-of-day SOC change at the day's mean tariff, so that methods
% that leave the battery fuller/emptier are compared fairly
out.termVal = (soc - init.soc) * plant.Ebess * soh * p.bess.etaD * mean(day.tariff(1:T));
out.costAdj     = sum(out.cost) - out.termVal;
out.costTrueAdj = sum(out.costTrue) - out.termVal;
out.throughput = sum(abs(out.a)) * p.dt;
out.Edis = sum(max(out.a, 0)) * p.dt;
if plant.hasBess
    [out.dCyc, out.dCal] = soh_degradation(out.soc, T, p);
else
    out.dCyc = 0;  out.dCal = 0;
end
end
