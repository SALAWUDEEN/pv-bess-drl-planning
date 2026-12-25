function run_study(nWorkers)
%RUN_STUDY  Agents (5 seeds, tuned and default settings) on the three networks, the two
%   modified agents on the RTS-24, and PSO, GA and Bayesian optimisation on 30 unseen
%   scenarios (20 intact, 5 + 5 with an N-1 outage) and on the base case (10 seeds).
setup_paths;  nets = {'case_ng50', 'case_rts24', 'case_ieee57'};  J = {};
T = test_scenarios();  R = scenario_ranges();
for n = nets
    pp = planning_params(n{1});  d = fullfile(pp.out.dir, 'study');  if ~isfolder(d), mkdir(d); end
    kinds = {'tuned', 'default'};  if strcmp(n{1}, 'case_rts24'), kinds = [kinds, {'sweep', 'sweepN1'}]; end
    for m = kinds
        for s = 1:5
            J{end+1} = struct('net', n{1}, 'kind', m{1}, 'sc', [], 'seed', s, ...
                'file', fullfile(d, sprintf('%s_s%d.mat', m{1}, s))); %#ok<*AGROW>
        end
    end
end
for n = nets
    pp = planning_params(n{1});  d = fullfile(pp.out.dir, 'study');
    for m = {'pso', 'ga', 'bo'}
        for i = 1:numel(T)
            J{end+1} = struct('net', n{1}, 'kind', m{1}, 'sc', T(i), 'seed', i, ...
                'file', fullfile(d, sprintf('%s_t%02d.mat', m{1}, i)));
        end
        for s = 1:10
            J{end+1} = struct('net', n{1}, 'kind', m{1}, 'sc', struct('u', R.nom, 'cond', 'normal'), ...
                'seed', 100 + s, 'file', fullfile(d, sprintf('%s_nom%02d.mat', m{1}, s)));
        end
    end
end
run_jobs(J, nWorkers);
end
