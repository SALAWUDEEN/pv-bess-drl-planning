function met = planning_eval(design, ctx)
%PLANNING_EVAL  Annual performance of a candidate design for the planning objective:
%   time-series AC power flow over the weighted representative days with the
%   rule-based dispatch (fast and deterministic), plus ATC at the annual peak hour.
p = ctx.p;
plant = make_plant(design, p);
polMaker = @(day) @(st) policy_rule(st, plant, p);
met = annual_operation(ctx.sys, plant, ctx.days, ctx.rep, polMaker, p, ctx.peakIdx, ctx.peakHour, true);
end
