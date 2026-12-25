function time_training(net, nEp)
%TIME_TRAINING  One complete training run with the settings of the study, alone on the computer, with its breakdown:
%   scenario reset (power flow without plant), design evaluations, validation, and the rest (network updates, overhead).
%   The agent is discarded. Also the time per scenario of a trained agent and the optimisers.
global TT %#ok<GVMIS>
r = fileparts(mfilename('fullpath'));  addpath(fileparts(r));  setup_paths;
pp = planning_params(net);  S = load(fullfile(pp.out.dir, 'setup.mat'));  T = test_scenarios();
TT = struct('reset', 0, 'step', 0);  oi = rlNumericSpec([31 1]);  ai = rlNumericSpec([7 1], 'LowerLimit', -1, 'UpperLimit', 1);
env = rlFunctionEnv(oi, ai, @(a, st) wstep(a, st), @() wreset(S));
mk = @() make_sac_agent(oi, ai, 'tuned');
op = @(n) rlTrainingOptions('MaxEpisodes', n, 'MaxStepsPerEpisode', 8, 'Plots', 'none', 'Verbose', false, 'StopTrainingCriteria', 'EpisodeCount', 'StopTrainingValue', n);
val = sample_scenarios(12, RandStream('mt19937ar', 'Seed', 555), 'normal');  vc = arrayfun(@(s) scenario_context(S, s), val, 'UniformOutput', false);
TT = struct('reset', 0, 'step', 0);  rng(1, 'twister');  g = mk();  train(g, env, op(60));          % warm-up and compilation
rng(1, 'twister');  g = mk();
TT = struct('reset', 0, 'step', 0);  R = struct('net', net, 'threads', maxNumCompThreads, 'nEp', nEp, 'block', [], 'val', 0, 'total', 0);  t0 = tic;
for b = 1:ceil(nEp / 200)
    g.UseExplorationPolicy = true;  t = tic;  train(g, env, op(min(200, nEp)));  R.block(b) = toc(t);
    t = tic;  cellfun(@(x) plan_with_agent(g, x).FBest, vc);  R.val = R.val + toc(t);  fprintf('%s block %d: %.1f s\n', net, b, R.block(b));
end
R.total = toc(t0);  R.reset = TT.reset;  R.step = TT.step;
A = load(fullfile(pp.out.dir, 'study', 'tuned_s1.mat'), 'agent');
for i = 1:3, c = scenario_context(S, T(i));  plan_with_agent(A.agent, c);  t = tic;  plan_with_agent(A.agent, c);  R.ai(i) = toc(t); end
for m = {'pso', 'ga', 'bo'}, q = run_optimiser(m{1}, S, T(1), 1);  R.(m{1}) = q.time; end
f = fopen(fullfile(fileparts(pp.out.dir), ['timing_' net '.json']), 'w');  fprintf(f, '%s', jsonencode(R));  fclose(f);  disp(jsonencode(R));
end
function [obs, st] = wreset(S)
global TT %#ok<GVMIS>
t = tic;  [obs, st] = plan_reset(scenario_context(S, sample_scenarios(1, RandStream.getGlobalStream, 'normal')));  TT.reset = TT.reset + toc(t);
end
function [obs, r, done, st] = wstep(a, st)
global TT %#ok<GVMIS>
t = tic;  [obs, r, done, st] = plan_step(a, st);  TT.step = TT.step + toc(t);
end
