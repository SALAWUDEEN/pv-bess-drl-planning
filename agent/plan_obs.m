function o = plan_obs(st)
%PLAN_OBS  31-element state: scenario (9), best design (7), its cost, terms and penalty (6),
%   last design (7), its cost (1), step (1).
oh = @(k) double((1:4) == k);
v = @(g) max(min(4 * (fillm(g) - 0.6), 5), -5);
o = [st.ctx.obs, oh(st.best(1)), st.best(2:4), v(st.gBest), min(max(st.terms, -3), 3), min(st.pen, 3), ...
     oh(st.last(1)), st.last(2:4), v(st.gLast), st.t / 8]';
end
function g = fillm(g)
if isnan(g), g = 0.75; end                           % cost of building nothing
end
