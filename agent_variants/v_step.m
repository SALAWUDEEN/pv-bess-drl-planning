function [obs, r, done, st] = v_step(a, st)
%V_STEP  Site sweep: the first four evaluations visit the four candidate sites in turn,
%   the last four refine the best one. The agent only decides the three sizes, so there
%   is no discontinuous site choice. Cost, reward and radii are those of PLAN_STEP.
if iscell(a), a = a{1}; end
if st.t < st.n, k = st.t + 1; else, k = st.best(1); end
s = -ones(4, 1);  s(k) = 1;
[obs, r, done, st] = plan_step([s; double(a(:))], st);  obs = [obs; st.feat];
end
