function sensitivity_job(j, S)
%SENSITIVITY_JOB  One penalty-weight ('lambda') or dispatch ('dispatch') job, saved to j.file.
pp = planning_params(j.net);
switch j.kind
    case 'lambda'                                            % PSO with another penalty weight
        S.p.pso.penalty = j.lam;  c = scenario_context(S, j.sc);  q = S.p.pso;  L = EvalLog(c);
        if j.lam ~= 5
            pso_optimize(@(z) L.f(z), c.lb, c.ub, q, S.p.seed + j.seed);
            z = L.z;
        else
            r = load(fullfile(pp.out.dir, 'study', j.ref));  z = r.z;
        end
        [F, d] = design_cost(z, c);  e = S.p.econ;  m = d.met;  b = c.base; %#ok<ASGLU>
        B = c.p.econ.budget;  part = [max(0, d.capex - B) / B, max(0, c.p.req.powerFrac * z(2) - z(3)) / max(c.p.req.powerFrac * z(2), eps) * (z(2) > 0.5), ...
            max(0, m.violH - b.violH) / max(b.violH, 24), max(0, m.overH - b.overH) / 24];
        F0 = d.F0;  terms = d.terms;  pen = d.penalty;  bus = d.design.bus;  capex = d.capex;  viol = [b.violH m.violH];
        save(j.file, 'z', 'F0', 'terms', 'pen', 'part', 'bus', 'capex', 'viol');
    case 'dispatch'                                          % rule against perfect-foresight dynamic programming
        R = scenario_ranges();  best = [];
        for s = 1:10
            r = load(fullfile(pp.out.dir, 'study', sprintf('pso_nom%02d.mat', s)));  if isempty(best) || r.F < best.F, best = r; end
        end
        p = S.p;  p.econ.lambdaV = 0;  p.req.powerFrac = R.nom(6);  k = [1 1.5 2];  out = zeros(numel(k), 2, 6);
        days = arrayfun(@(d) get_day(S.prof, d, p), S.rep.days(:), 'UniformOutput', false);
        for i = 1:numel(k)
            des = struct('bus', S.scr.keep(best.z(1)), 'Ppv', best.z(2), 'Pbess', k(i) * best.z(3), 'Ebess', k(i) * best.z(3) * best.z(4));
            pl = make_plant(des, p);  pol = {@(day) @(st) policy_rule(st, pl, p), @(day) seqpol(dispatch_dp(S.sys, pl, day, p))};
            for m = 1:2
                y = annual_operation(S.sys, pl, days, S.rep, pol{m}, p, [], 1, false);
                out(i, m, :) = [y.costTrueAdj, y.calC, y.EFC, y.lifeYears, y.violH, y.overH];
            end
        end
        fix = @(kk) kk * best.z(3) * (p.bess.capexP + p.bess.capexE * best.z(4)) * crf(p.econ.r, p.econ.Y) + kk * best.z(3) * (p.bess.omPerMW + p.bess.omPerMWh * best.z(4));
        fixed = arrayfun(fix, k);  z = best.z;  save(j.file, 'out', 'k', 'fixed', 'z');
end
end
function f = seqpol(a)
f = @(st) a(mod(st.hod, 24) + 1);
end
