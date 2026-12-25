function out = run_optimiser(name, S, sc, seed)
%RUN_OPTIMISER  Solve one scenario from scratch with 'pso', 'ga' or 'bo'.
%   S: network data from PREPARE_NETWORKS, sc: scenario. Every method uses the same
%   objective (DESIGN_COST) as the agent.
ctx = scenario_context(S, sc);  L = EvalLog(ctx);  q = S.p;  t0 = tic;
switch name
    case 'pso'
        pso_optimize(@(z) L.f(z), ctx.lb, ctx.ub, q.pso, q.seed + seed);
    case 'ga'
        ga_optimize(@(z) L.f(z), ctx.lb, ctx.ub, q.ga, q.seed + seed);
    case 'bo'
        rng(q.seed + seed, 'twister');
        v = [optimizableVariable('s', compose('%d', 1:numel(ctx.cand)), 'Type', 'categorical'), ...
             optimizableVariable('pv', [ctx.lb(2) ctx.ub(2)]), ...
             optimizableVariable('pb', [ctx.lb(3) ctx.ub(3)]), ...
             optimizableVariable('h', [ctx.lb(4) ctx.ub(4)])];
        bayesopt(@(x) squash(L.f([str2double(char(x.s)) x.pv x.pb x.h])), v, ...
            'MaxObjectiveEvaluations', q.bo.nEval, 'NumSeedPoints', q.bo.nSeed, ...
            'AcquisitionFunctionName', 'expected-improvement-plus', ...
            'IsObjectiveDeterministic', true, 'PlotFcn', [], 'Verbose', 0);
    otherwise
        error('Unknown optimiser %s', name);
end
out = struct('time', toc(t0), 'F', L.best, 'z', L.z, 'trace', L.trace, 'base', ctx.base, 'sc', sc);
[~, out.det] = design_cost(L.z, ctx);
end
