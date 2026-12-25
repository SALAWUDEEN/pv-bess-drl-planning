function st = v_plan(agent, ctx, feat)
%V_PLAN  Design one scenario with a trained modified agent.
agent.UseExplorationPolicy = false;  [obs, st] = v_reset(ctx, feat);  done = false;
while ~done, [obs, ~, done, st] = v_step(getAction(agent, {obs}), st); end
end
