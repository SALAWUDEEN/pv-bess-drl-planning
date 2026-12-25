function prepare_networks(nets)
%PREPARE_NETWORKS  Shared data of each network (profiles, case, representative days, sites).
setup_paths;
if nargin < 1, nets = {'case_ng50', 'case_rts24', 'case_ieee57'}; end
for n = nets
    [S.prof, S.sys, S.rep, S.p] = load_net(n{1});
    S.scr = sensitivity_screening(S.sys, S.prof, S.rep, S.p);
    S.violRef = 1;  S.lossRef = 1;  R = scenario_ranges();
    c = scenario_context(S, struct('u', R.nom, 'cond', 'normal'));
    S.violRef = max(c.base.violH, 1000);  S.lossRef = c.base.Eloss;
    save(fullfile(S.p.out.dir, 'setup.mat'), '-struct', 'S');
    fprintf('%s sites %s\n', n{1}, strjoin(S.sys.busName(S.scr.keep), ', '));
    for L = [0.85 1.10]
        for q = {'normal', 'N-1 A', 'N-1 B'}
            u = R.nom;  u(1) = L;  c = scenario_context(S, struct('u', u, 'cond', q{1}));  b = c.base;
            fprintf('  load %.2f %-6s nonconv %d viol %.0f over %.0f ATC %.0f\n', L, q{1}, b.nonconv, b.violH, b.overH, b.ATC);
        end
    end
end
end
