function scr = sensitivity_screening(sys, prof, rep, p)
%SENSITIVITY_SCREENING  Rank candidate buses by loss, voltage and
%   transfer sensitivities at the annual peak hour, and keep
%   the best p.screen.nKeep as the PSO siting search space.
%     loss sensitivity    dPloss/dP   (P injection of dP MW)
%     voltage sensitivity dVmin/dQ    (Q injection of dQ MVAr)
%     ATC sensitivity     dATC/dP
day = get_day(prof, rep.peakDay, p);
t = rep.peakHour;
[Pd, Qd] = hour_loads(sys, day.loadpu(t, :), day.pvpu(t), 1);
r0 = solve_hour(sys, Pd, Qd, [], []);
atc0 = compute_atc(sys, Pd, Qd, [], p);
vmin0 = min(r0.Vm(sys.mon));
cand = sys.candPool;
n = numel(cand);
dLoss = zeros(n, 1);  dVmin = zeros(n, 1);  dVDI = zeros(n, 1);  dATC = zeros(n, 1);
for i = 1:n
    c = cand(i);
    Pd1 = Pd;  Pd1(c) = Pd1(c) - p.screen.dP;
    r1 = solve_hour(sys, Pd1, Qd, [], r0.V);
    dLoss(i) = (r1.lossMW - r0.lossMW) / p.screen.dP;
    Qd2 = Qd;  Qd2(c) = Qd2(c) - p.screen.dQ;
    r2 = solve_hour(sys, Pd, Qd2, [], r0.V);
    dVmin(i) = (min(r2.Vm(sys.mon)) - vmin0) / p.screen.dQ;
    dVDI(i) = (sum((r2.Vm(sys.mon) - 1).^2) - sum((r0.Vm(sys.mon) - 1).^2)) / p.screen.dQ;
    dATC(i) = (compute_atc(sys, Pd1, Qd, [], p) - atc0) / p.screen.dP;
end
nz = @(x) x / max(max(abs(x)), eps);
score = (nz(-dLoss) + nz(dVmin) + nz(dATC)) / 3;
[~, order] = sort(score, 'descend');
keep = cand(order(1:min(p.screen.nKeep, n)));
Bus = cand;  Name = sys.busName(cand)';
scr.table = table(Bus, Name, dLoss, dVmin, dVDI, dATC, score, ...
    'VariableNames', {'Bus', 'Name', 'dLoss_MWperMW', 'dVmin_puPerMVAr', 'dVDI_perMVAr', 'dATC_MWperMW', 'Score'});
scr.table = scr.table(order, :);
scr.keep = keep(:);
scr.peak = struct('day', rep.peakDay, 'hour', t, 'Vmin', vmin0, 'loss', r0.lossMW, 'ATC', atc0);
end
