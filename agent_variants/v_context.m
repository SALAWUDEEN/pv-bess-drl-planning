function [ctx, f] = v_context(S, sc, br, withFeatures)
%V_CONTEXT  Planning problem (branch br out of service) and its topology features.
S = set_outage(S, br);  ctx = scenario_context(S, sc);  f = zeros(0, 1);
if withFeatures, f = site_features(S, sc); end
end
