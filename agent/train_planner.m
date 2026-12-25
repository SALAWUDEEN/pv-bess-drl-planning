function [agent, log] = train_planner(S, seed, nEp, blk, settings)
%TRAIN_PLANNER  Soft actor-critic planner. A fresh random scenario every episode; the
%   agent with the lowest mean cost on 12 fixed validation scenarios is kept.
%   nEp episodes, validated every blk episodes; settings: 'tuned' or 'default' (MAKE_SAC_AGENT).
if nargin < 5, settings = 'tuned'; end
rng(seed, 'twister');
oi = rlNumericSpec([31 1]);  ai = rlNumericSpec([7 1], 'LowerLimit', -1, 'UpperLimit', 1);
env = rlFunctionEnv(oi, ai, @plan_step, @() plan_reset(scenario_context(S, sample_scenarios(1, RandStream.getGlobalStream, 'normal'))));
agent = make_sac_agent(oi, ai, settings);
val = sample_scenarios(12, RandStream('mt19937ar', 'Seed', 555), 'normal');
vc = arrayfun(@(s) scenario_context(S, s), val, 'UniformOutput', false);
nB = ceil(nEp / blk);  log = struct('reward', [], 'ep', zeros(nB, 1), 'val', zeros(nB, 1), 'best', Inf, 'bestEp', 0, 'time', 0);
t0 = tic;  best = getActor(agent);
for b = 1:nB
    agent.UseExplorationPolicy = true;
    st = train(agent, env, rlTrainingOptions('MaxEpisodes', blk, 'MaxStepsPerEpisode', 8, 'Plots', 'none', ...
        'Verbose', false, 'StopTrainingCriteria', 'EpisodeCount', 'StopTrainingValue', blk));
    log.reward = [log.reward; st.EpisodeReward(:)];
    c = cellfun(@(x) squash(plan_with_agent(agent, x).FBest), vc);
    log.ep(b) = b * blk;  log.val(b) = mean(c);
    if mean(c) < log.best, log.best = mean(c);  log.bestEp = b * blk;  best = getActor(agent); end
    fprintf('%s seed %d ep %d val %.4f best %.4f  %.0f s\n', S.p.net, seed, b * blk, mean(c), log.best, toc(t0));
end
log.time = toc(t0);
agent = setActor(agent, best);
end
