function sys = set_pv_penetration(sys, pen)
%SET_PV_PENETRATION  Background PV = pen x peak demand of the study-area buses,
%   shared in proportion to each bus's peak load.
sys.pvBaseMWp = zeros(sys.nb, 1);
sys.pvBaseMWp(sys.areaBus) = pen * sys.PdPeak(sys.areaBus);
end
