function [obs, st] = plan_reset(ctx)
%PLAN_RESET  Start of an episode: only the scenario is known.
st.ctx = ctx;  st.t = 0;  st.n = numel(ctx.cand);
st.best = zeros(1, 4);  st.last = zeros(1, 4);       % [site, sizes in [-1,1]]
st.gBest = NaN;  st.gLast = NaN;  st.terms = zeros(1, 4);  st.pen = 0;
st.FBest = Inf;  st.zBest = [];  st.trace = [];
obs = plan_obs(st);
end
