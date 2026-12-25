function one_job(j)
%ONE_JOB  Train one agent, or run one optimiser on one scenario, and save the result.
setup_paths;  pp = planning_params(j.net);  S = load(fullfile(pp.out.dir, 'setup.mat'));
switch j.kind
    case {'tuned', 'default'}
        [agent, log] = train_planner(S, j.seed, 2000, 200, j.kind);  save(j.file, 'agent', 'log');
    case {'sweep', 'sweepN1'}
        [agent, log] = v_train(S, j.seed, 2000, 200, j.kind);  save(j.file, 'agent', 'log');
    case {'pso', 'ga', 'bo'}
        out = run_optimiser(j.kind, S, j.sc, j.seed);  save(j.file, '-struct', 'out');
    otherwise
        sensitivity_job(j, S);
end
end
