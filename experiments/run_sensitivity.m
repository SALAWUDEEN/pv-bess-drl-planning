function run_sensitivity(nWorkers)
%RUN_SENSITIVITY  Penalty weight (Nigerian network) and dispatch rule against dynamic
%   programming (all networks). Needs the PSO results of RUN_STUDY. Writes sensitivity.json.
setup_paths;  J = {};  T = test_scenarios();  R = scenario_ranges();  pp = planning_params('case_ng50');
res = fileparts(pp.out.dir);  d = fullfile(res, 'sensitivity');  if ~isfolder(d), mkdir(d); end
nets = {'case_ng50', 'case_rts24', 'case_ieee57'};
for n = nets
    J{end+1} = struct('kind', 'dispatch', 'net', n{1}, 'file', fullfile(d, ['dispatch_' n{1} '.mat'])); %#ok<*AGROW>
end
for lam = [5 50 500]
    for i = 1:31
        if i <= 30
            sc = T(i);  ref = sprintf('pso_t%02d.mat', i);
        else
            sc = struct('u', R.nom, 'cond', 'normal');  ref = 'pso_nom01.mat';
        end
        J{end+1} = struct('kind', 'lambda', 'net', 'case_ng50', 'lam', lam, 'sc', sc, 'seed', i, ...
            'ref', ref, 'file', fullfile(d, sprintf('lam%d_%02d.mat', lam, i)));
    end
end
run_jobs(J, nWorkers);
for n = nets, X.dispatch.(n{1}) = load(fullfile(d, ['dispatch_' n{1} '.mat'])); end
for lam = [5 50 500]
    for i = 1:31, Y(i) = load(fullfile(d, sprintf('lam%d_%02d.mat', lam, i))); end
    X.(sprintf('lam%d', lam)) = Y;
end
fid = fopen(fullfile(res, 'sensitivity.json'), 'w');  fprintf(fid, '%s', jsonencode(X));  fclose(fid);
end
