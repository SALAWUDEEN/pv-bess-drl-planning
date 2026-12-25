function [agent, log] = v_train(S, seed, nEp, blk, variant)
%V_TRAIN  Modified agents, trained with the toolbox default settings:
%   'sweep'   : site sweep (the agent only decides the sizes, see V_STEP)
%   'sweepN1' : site sweep, topology features, and a random outage in half of the episodes
%   Same budget, validation scenarios and seeds as TRAIN_PLANNER.
global TT %#ok<GVMIS>
TT = struct('reset', 0, 'step', 0);
S.mpc0 = S.sys.mpc;  n1 = strcmp(variant, 'sweepN1');  pool = 0;
if n1, pool = outage_pool(S); end
rng(seed, 'twister');
nf = 12 * n1;  na = 3;
oi = rlNumericSpec([31 + nf 1]);  ai = rlNumericSpec([na 1], 'LowerLimit', -1, 'UpperLimit', 1);
env = rlFunctionEnv(oi, ai, @(a, st) tstep(a, st), @() treset(S, pool, n1));
agent = make_sac_agent(oi, ai, 'default');
val = sample_scenarios(12, RandStream('mt19937ar', 'Seed', 555), 'normal');  rs = RandStream('mt19937ar', 'Seed', 556);
vc = cell(12, 1);  vf = cell(12, 1);
for i = 1:12
    br = 0;  if n1 && i > 6, br = pool(randi(rs, numel(pool))); end
    [vc{i}, vf{i}] = v_context(S, val(i), br, n1);
end
nB = ceil(nEp / blk);  log = struct('reward', [], 'ep', zeros(nB, 1), 'val', zeros(nB, 1), 'best', Inf, 'bestEp', 0, 'time', 0, 'tTrain', 0, 'tVal', 0, 'pool', pool);
t0 = tic;  best = getActor(agent);
for b = 1:nB
    agent.UseExplorationPolicy = true;  t1 = tic;
    st = train(agent, env, rlTrainingOptions('MaxEpisodes', blk, 'MaxStepsPerEpisode', 8, 'Plots', 'none', ...
        'Verbose', false, 'StopTrainingCriteria', 'EpisodeCount', 'StopTrainingValue', blk));
    log.tTrain = log.tTrain + toc(t1);  log.reward = [log.reward; st.EpisodeReward(:)];  t1 = tic;
    c = cellfun(@(x, f) squash(v_plan(agent, x, f).FBest), vc, vf);
    log.ep(b) = b * blk;  log.val(b) = mean(c);
    if mean(c) < log.best, log.best = mean(c);  log.bestEp = b * blk;  best = getActor(agent); end
    log.tVal = log.tVal + toc(t1);
end
log.time = toc(t0);  log.tReset = TT.reset;  log.tStep = TT.step;
agent = setActor(agent, best);
end

function [obs, st] = treset(S, pool, n1)
global TT %#ok<GVMIS>
t = tic;  g = RandStream.getGlobalStream;  sc = sample_scenarios(1, g, 'normal');  br = 0;
if n1 && rand(g) < 0.5, br = pool(randi(g, numel(pool))); end
[c, f] = v_context(S, sc, br, n1);  [obs, st] = v_reset(c, f);
TT.reset = TT.reset + toc(t);
end
function [obs, r, done, st] = tstep(a, st)
global TT %#ok<GVMIS>
t = tic;  [obs, r, done, st] = v_step(a, st);  TT.step = TT.step + toc(t);
end
