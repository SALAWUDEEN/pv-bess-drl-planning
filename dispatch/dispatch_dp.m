function [aSeq, info] = dispatch_dp(sysD, plant, day, p, init)
%DISPATCH_DP  Dynamic programming with perfect foresight of PV and load
%   (upper performance bound).
%   The hourly network cost of each discretised BESS action is obtained from an AC
%   power flow (it does not depend on SOC), then Bellman recursion runs on a
%   discretised SOC grid. The end-of-day SOC is valued at the day's mean tariff,
%   as in simulate_day.
if nargin < 5, init = struct('soc', p.bess.soc0, 'soh', 1); end
T = 24;  if isfield(p.dp, 'T'), T = p.dp.T; end      % look-ahead (h), day struct carries 48 h
A = linspace(-plant.Pbess, plant.Pbess, p.dp.nAct);
nA = numel(A);
C = zeros(T, nA);
V0 = [];
for t = 1:T
    [Pd, Qd] = hour_loads(sysD, day.loadpu(t, :), day.pvpu(t), day.growth);
    for k = 1:nA
        [hc, V] = eval_hour(sysD, plant, Pd, Qd, day.pvpu(t), A(k), day.tariff(t), p, V0);
        C(t, k) = hc.cost;
        if k == ceil(nA / 2) && hc.conv, V0 = V; end
    end
end
Eeff = plant.Ebess * init.soh;
s = linspace(p.bess.socMin, p.bess.socMax, p.dp.nSOC)';
% Each discrete action is clamped to the feasible power at the current SOC (as in
% simulate_day), so the battery can be filled or emptied exactly to its limits.
% Hourly cost of a clamped action is interpolated in the AC-power-flow cost table.
step = @(soc) deal_step(soc, A, plant, Eeff, p);
pm = mean(day.tariff(1:T));
Vf = zeros(numel(s), T + 1);
Vf(:, T + 1) = -(s - init.soc) * Eeff * p.bess.etaD * pm;
for t = T:-1:1
    [aE, Sn] = step(s);
    Q = interp1(A, C(t, :), aE) + reshape(interp1(s, Vf(:, t + 1), Sn(:)), size(Sn));
    Vf(:, t) = min(Q, [], 2);
end
aSeq = zeros(T, 1);
soc = init.soc;
for t = 1:T
    [aE, sn] = step(soc);
    q = interp1(A, C(t, :), aE) + interp1(s, Vf(:, t + 1), sn);
    [~, k] = min(q);
    aSeq(t) = aE(k);
    soc = sn(k);
end
info.C = C;  info.A = A;  info.V = Vf;
end

function [aE, Sn] = deal_step(soc, A, plant, Eeff, p)
%DEAL_STEP  Clamped actions and next SOC for column vector soc and action row A.
aMax = min(plant.Pbess, max(0, (soc - p.bess.socMin) * Eeff * p.bess.etaD / p.dt));
aMin = -min(plant.Pbess, max(0, (p.bess.socMax - soc) * Eeff / (p.bess.etaC * p.dt)));
aE = min(max(A, aMin), aMax);
Sn = soc - max(aE, 0) * p.dt / (p.bess.etaD * Eeff) - min(aE, 0) * p.bess.etaC * p.dt / Eeff;
Sn = min(max(Sn, p.bess.socMin), p.bess.socMax);
end
