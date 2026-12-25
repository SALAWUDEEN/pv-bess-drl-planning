function cdeg = deg_cost_rate(p, DoD, CE)
%DEG_COST_RATE  Degradation cost per MWh of throughput:
%   c_deg = (C_E - C_resid) / (2 * N_cyc(DoD) * DoD)        [US$/MWh]
%   and the per-step cost is C_deg,t = c_deg * (P_ch,t + P_dis,t) * dt.
%   The same c_deg is used in the PSO objective and in the RL reward.
if nargin < 2 || isempty(DoD), DoD = p.bess.socMax - p.bess.socMin; end
if nargin < 3 || isempty(CE), CE = p.bess.capexE; end
Cresid = p.bess.residFrac * CE;
cdeg = (CE - Cresid) ./ (2 * cycle_life(DoD, p) .* DoD);
end
