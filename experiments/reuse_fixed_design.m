function reuse_fixed_design()
%REUSE_FIXED_DESIGN  Cost of re-using the PSO base-case design, unchanged, in each of the
%   30 test scenarios. Shows whether adapting the design to the scenario matters.
setup_paths;  T = test_scenarios();  X = struct();
for n = {'case_ng50', 'case_rts24', 'case_ieee57'}
    pp = planning_params(n{1});  S = load(fullfile(pp.out.dir, 'setup.mat'));  b = [];
    for s = 1:10
        r = load(fullfile(pp.out.dir, 'study', sprintf('pso_nom%02d.mat', s)));
        if isempty(b) || r.F < b.F, b = r; end
    end
    F = zeros(1, 30);
    for i = 1:30, F(i) = design_cost(b.z, scenario_context(S, T(i))); end
    X.(n{1}) = F;  fprintf('%s  mean %.4f  median %.4f\n', n{1}, mean(F), median(F));
end
fid = fopen(fullfile(fileparts(pp.out.dir), 'fixed_design.json'), 'w');  fprintf(fid, '%s', jsonencode(X));  fclose(fid);
end
