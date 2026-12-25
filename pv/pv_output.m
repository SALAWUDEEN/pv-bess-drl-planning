function [P, Tc] = pv_output(Pstc, G, Ta, p)
%PV_OUTPUT  AC output of a PV plant:
%   P_pv(t) = P_stc * (G(t)/1000) * [1 + gamma*(T_c(t) - 25)] * eta_inv
%   with cell temperature from the NOCT model T_c = T_a + (NOCT - 20)/800 * G
%   and a lumped derate for soiling, mismatch and wiring.
Tc = Ta + (p.pv.NOCT - 20) / 800 .* G;
P = Pstc .* (G / 1000) .* (1 + p.pv.gamma .* (Tc - 25)) .* p.pv.etaInv .* p.pv.derate;
P = max(P, 0);
end
