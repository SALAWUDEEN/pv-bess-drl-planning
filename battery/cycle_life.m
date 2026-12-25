function N = cycle_life(DoD, p)
%CYCLE_LIFE  Cycles to end of life at a given depth of discharge (Woehler curve):
%   N(DoD) = Nref * DoD^-kp
N = p.bess.Nref * max(DoD, 1e-3) .^ (-p.bess.kp);
end
