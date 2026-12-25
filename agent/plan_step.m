function [obs, r, done, st] = plan_step(a, st)
%PLAN_STEP  Apply action a (7 x 1 in [-1,1]): four site scores and three sizes.
%   The first proposal spans the whole design space; later ones move around the
%   best design with a shrinking radius. The reward is the cost reduction.
rad = [1 0.6 0.4 0.3 0.2 0.15 0.10 0.05];
a = min(max(double(a(:))', -1), 1);  a(~isfinite(a)) = 0;
st.t = st.t + 1;
[~, k] = max(a(1:st.n));
c = zeros(1, 3);  if st.t > 1, c = st.best(2:4); end
s = min(max(c + rad(st.t) * a(5:7), -1), 1);
ctx = st.ctx;
z = [k, ctx.lb(2:4) + (s + 1) / 2 .* (ctx.ub(2:4) - ctx.lb(2:4))];
[F, det] = design_cost(z, ctx);
g = squash(F);
st.last = [k s];  st.gLast = g;
if st.t == 1, ref = 0.75; else, ref = st.gBest; end
if st.t == 1 || g < st.gBest
    r = ref - g;
    st.best = [k s];  st.gBest = g;  st.FBest = F;  st.zBest = z;
    st.terms = det.terms(:)';  st.pen = squash(det.penalty);
else
    r = 0;
end
r = 5 * r;
st.trace(end + 1) = st.FBest;
done = st.t >= numel(rad);
obs = plan_obs(st);
end
