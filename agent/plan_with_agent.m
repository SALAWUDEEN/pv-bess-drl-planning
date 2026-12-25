function st = plan_with_agent(agent, ctx)
%PLAN_WITH_AGENT  Design one scenario with a trained agent (no exploration noise).
agent.UseExplorationPolicy = false;
[obs, st] = plan_reset(ctx);  done = false;
while ~done
    a = getAction(agent, {obs});  if iscell(a), a = a{1}; end
    [obs, ~, done, st] = plan_step(a, st);
end
end
