function evaluate_study()
%EVALUATE_STUDY  Apply the trained agents to the unseen scenarios and the base case, check
%   the base-case designs over all 8760 h (intact and N-1), and export to JSON.
setup_paths;  nets = {'case_ng50', 'case_rts24', 'case_ieee57'};  T = test_scenarios();  R = scenario_ranges();
if isempty(gcp('nocreate')), parpool('Processes'); end
X = struct();
for n = 1:3
    pp = planning_params(nets{n});  S = load(fullfile(pp.out.dir, 'setup.mat'));  d = fullfile(pp.out.dir, 'study');
    all = [T; struct('u', R.nom, 'cond', 'normal')];  nT = numel(all);
    ag = cell(1, 5);  O = struct();
    for s = 1:5
        a = load(fullfile(d, sprintf('tuned_s%d.mat', s)));  ag{s} = a.agent;
        O.train(s) = struct('reward', a.log.reward', 'ep', a.log.ep', 'val', a.log.val', 'bestEp', a.log.bestEp, 'time', a.log.time);
    end
    [~, sBest] = min(arrayfun(@(t) min(t.val), O.train));
    tr = cell(nT, 1);
    parfor i = 1:nT
        ctx = scenario_context(S, all(i));  q = cell(1, 5);
        for s = 1:5
            t0 = tic;  st = plan_with_agent(ag{s}, ctx);  el = toc(t0);  [F, det] = design_cost(st.zBest, ctx);
            q{s} = struct('F', F, 'z', st.zBest, 'trace', st.trace, 'time', el, 'pen', det.penalty, 'terms', det.terms, 'bus', det.design.bus);
        end
        tr{i} = struct('u', all(i).u, 'cond', all(i).cond, 'ai', [q{:}]);
    end
    O.ai = [tr{:}];  O.sBest = sBest;
    vr = {'default'};  if strcmp(nets{n}, 'case_rts24'), vr = {'default', 'sweep', 'sweepN1'}; end
    for v = vr, O.variants.(v{1}) = eval_variant(S, d, v{1}, all); end
    for m = {'pso', 'ga', 'bo'}
        c = cell(1, 40);
        for i = 1:40
            if i <= 30, f = sprintf('%s_t%02d.mat', m{1}, i); else, f = sprintf('%s_nom%02d.mat', m{1}, i - 30); end
            r = load(fullfile(d, f));
            c{i} = struct('F', r.F, 'z', r.z, 'trace', r.trace, 'time', r.time, 'pen', r.det.penalty, 'terms', r.det.terms, 'bus', r.det.design.bus);
        end
        O.(m{1}) = [c{:}];
    end
    % full-year check of the base-case designs
    D = {O.ai(31).ai(sBest), best(O.pso(31:40)), best(O.ga(31:40)), best(O.bo(31:40))};
    p = S.p;  days = arrayfun(@(k) get_day(S.prof, k, p), (1:365)', 'UniformOutput', false);
    rep = struct('w', ones(365, 1));  conds = {'normal', 'N-1 A', 'N-1 B'};  job = [];
    for c = 1:3, for k = 0:4, job = [job; c k]; end, end %#ok<AGROW>
    y = cell(size(job, 1), 1);
    parfor q = 1:size(job, 1)
        k = job(q, 2);
        if k == 0, des = struct('bus', S.scr.keep(1), 'Ppv', 0, 'Pbess', 0, 'Ebess', 0);
        else, z = D{k}.z;  des = struct('bus', D{k}.bus, 'Ppv', z(2), 'Pbess', z(3), 'Ebess', z(3) * z(4)); end
        pl = make_plant(des, p);
        y{q} = annual_operation(apply_contingency(S.sys, conds{job(q, 1)}), pl, days, rep, @(day) @(st) policy_rule(st, pl, p), p, S.rep.peakDay, S.rep.peakHour, true);
    end
    for q = 1:size(job, 1)
        b = y{job(:, 1) == job(q, 1) & job(:, 2) == 0};  m = y{q};
        r = struct('cond', conds{job(q, 1)}, 'method', job(q, 2), 'Eloss', m.Eloss, 'VDI', m.VDI, 'violH', m.violH, 'overH', m.overH, 'ATC', m.ATC, ...
            'Vmin', m.Vmin, 'maxLoad', m.maxLoad, 'EFC', m.EFC, 'life', min(m.lifeYears, 999), 'nonconv', m.nonconv, 'saving', b.energyC + b.lossC - m.energyC - m.lossC);
        r.capex = 0;  r.npv = 0;  r.lcos = 0;  r.payback = 0;
        if job(q, 2) > 0
            te = techno_economics(m.plant, m, b, p);
            r.capex = te.capex;  r.npv = te.NPV;  r.lcos = te.LCOS;  r.payback = te.payback;
        end
        O.year(q) = r;
    end
    O.net = nets{n};  O.sites = S.scr.keep;  O.siteNames = S.sys.busName(S.scr.keep);
    O.screen = S.scr.table.Score(1:4);
    O.repDays = S.rep.days;  O.repW = S.rep.w;
    X.(nets{n}) = O;
    fprintf('%s final done\n', nets{n});
end
P = load(fullfile(pp.out.dir, 'setup.mat'));
X.profiles = struct('pv', P.prof.pvpu(1:8760), 'load', P.prof.loadpu(1:8760, :), 'tariff', P.prof.tariff(1:24));
fid = fopen(fullfile(fileparts(pp.out.dir), 'evaluation.json'), 'w');  fprintf(fid, '%s', jsonencode(X));  fclose(fid);
end

function b = best(r)
[~, i] = min([r.F]);  b = r(i);
end

function V = eval_variant(S, d, name, sc)
%EVAL_VARIANT  Costs and sites of the default or modified agents on every scenario.
S.mpc0 = S.sys.mpc;  V.F = zeros(numel(sc), 5);  V.bus = V.F;  V.z = zeros(numel(sc), 5, 4);
for s = 1:5
    a = load(fullfile(d, sprintf('%s_s%d.mat', name, s)));
    for i = 1:numel(sc)
        c = scenario_context(S, sc(i));
        if strcmp(name, 'default')
            st = plan_with_agent(a.agent, c);
        else
            f = zeros(0, 1);  if strcmp(name, 'sweepN1'), f = site_features(S, sc(i)); end
            st = v_plan(a.agent, c, f);
        end
        [V.F(i, s), q] = design_cost(st.zBest, c);  V.bus(i, s) = q.design.bus;  V.z(i, s, :) = st.zBest;
    end
    V.time(s) = a.log.time;  V.val(s) = a.log.best;
end
end
