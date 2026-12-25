function [obs, st] = v_reset(ctx, feat)
%V_RESET  Start of an episode for the modified agents (feat: optional topology features).
[obs, st] = plan_reset(ctx);  st.feat = feat(:);  obs = [obs; st.feat];
end
