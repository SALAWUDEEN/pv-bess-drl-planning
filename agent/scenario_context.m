function ctx = scenario_context(S, sc)
%SCENARIO_CONTEXT  Planning problem of one scenario (prices, load, budget, storage
%   rule, network condition). Uses the same evaluator for every method.
p = S.p;  u = sc.u;
p.scen.loadScale = u(1);
p.bess.capexE = p.bess.capexE * u(2);  p.bess.capexP = p.bess.capexP * u(2);
p.pv.capex = p.pv.capex * u(3);
p.scen.tariffScale = u(4);
p.econ.budget = u(5) * 1e6;
p.req.powerFrac = u(6);
sys = apply_contingency(S.sys, sc.cond);
ctx = planning_context(sys, S.prof, S.rep, S.scr.keep, p, true);
ctx.lb = [1 0 0 p.bess.minEP];                      % z = [site, PV MW, BESS MW, duration h]
ctx.ub = [numel(ctx.cand) p.pso.ub(2) p.pso.ub(3) p.bess.maxEP];
R = scenario_ranges();
ctx.obs = [2 * (u - R.lo) ./ (R.hi - R.lo) - 1, ctx.base.ATC / 200, ctx.base.violH / S.violRef, ctx.base.Eloss / S.lossRef];
ctx.sc = sc;
end
