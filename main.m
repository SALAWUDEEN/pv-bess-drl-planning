function main(mode, nWorkers)
%MAIN  Deep reinforcement learning for siting and sizing PV-battery plants.
%   main                 quick check on the RTS-24 (the results are not meaningful)
%   main('full', 8)      complete study with 8 parallel workers (many hours, can be resumed)
if nargin < 1, mode = 'quick'; end
if nargin < 2, nWorkers = 4; end
addpath(fileparts(mfilename('fullpath')));  setup_paths;
validate_powerflow();
switch mode
    case 'quick'
        prepare_networks({'case_rts24'});
        p = planning_params('case_rts24');  S = load(fullfile(p.out.dir, 'setup.mat'));
        S.p.pso.nParticles = 8;  S.p.pso.nIter = 5;  S.p.ga.pop = 8;  S.p.ga.nGen = 6;  S.p.bo.nEval = 20;
        R = scenario_ranges();  sc = struct('u', R.nom, 'cond', 'normal');
        agent = train_planner(S, 1, 60, 30);                       % far too short to learn
        st = plan_with_agent(agent, scenario_context(S, sc));
        show('SAC', S, st.zBest, st.FBest, numel(st.trace));
        for m = {'pso', 'ga', 'bo'}
            r = run_optimiser(m{1}, S, sc, 1);  show(upper(m{1}), S, r.z, r.F, numel(r.trace));
        end
    case 'full'
        prepare_networks();
        run_study(nWorkers);
        evaluate_study();
        reuse_fixed_design();
        run_sensitivity(nWorkers);
        delete(gcp('nocreate'));                                   % timing needs an idle computer
        for n = {'case_ng50', 'case_rts24', 'case_ieee57'}, time_training(n{1}, 2000); end
    otherwise
        error('Use main(''quick'') or main(''full'', nWorkers).');
end
end

function show(name, S, z, F, n)
fprintf('%-4s cost %.4f  site %-7s PV %5.1f MW  battery %5.1f MW, %.1f h  (%d evaluations)\n', ...
    name, F, S.sys.busName{S.scr.keep(z(1))}, z(2), z(3), z(4), n);
end
