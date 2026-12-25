function agent = make_sac_agent(oi, ai, settings)
%MAKE_SAC_AGENT  Soft actor-critic agent, two hidden layers of 128 units per network.
%   settings: 'tuned' (settings of the study) or 'default' (toolbox defaults).
%   The options must be passed when the agent is created: agent.AgentOptions returns a
%   copy, and editing that copy does not change the agent.
in = rlAgentInitializationOptions('NumHiddenUnit', 128);
if strcmp(settings, 'default'), agent = rlSACAgent(oi, ai, in);  return; end
o = rlSACAgentOptions('SampleTime', 1, 'DiscountFactor', 0.95, 'MiniBatchSize', 128, ...
    'ExperienceBufferLength', 1e5, 'NumWarmStartSteps', 400, 'TargetSmoothFactor', 5e-3);
o.ActorOptimizerOptions = rlOptimizerOptions('LearnRate', 5e-4, 'GradientThreshold', 1);
o.CriticOptimizerOptions = repmat(rlOptimizerOptions('LearnRate', 1e-3, 'GradientThreshold', 1), 1, 2);
agent = rlSACAgent(oi, ai, in, o);
q = agent.AgentOptions;                                % read back what the agent really uses
assert(q.MiniBatchSize == 128 && q.DiscountFactor == 0.95 && all([q.CriticOptimizerOptions.LearnRate] == 1e-3));
end
