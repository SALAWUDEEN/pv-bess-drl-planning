function [atc, info] = compute_atc(sys, Pd, Qd, pl, p)
%COMPUTE_ATC  Available transfer capability of the study area.
%   Demand at the study-area buses is raised uniformly (constant power factor) and
%   supplied by the other generators until the first limit:
%   a monitored voltage below p.vmin, a branch above its rating, or divergence.
%   Repeated power flows with bisection; returns additional MW transfer.
sink  = sys.areaBus;
share = Pd(sink);
if sum(share) <= 0, share = ones(size(sink)); end
share = share / sum(share);
qr = sys.QdPeak(sink) ./ max(sys.PdPeak(sink), 1e-6);

    function ok = feasible(dP)
        Pd2 = Pd;  Qd2 = Qd;
        Pd2(sink) = Pd2(sink) + dP * share;
        Qd2(sink) = Qd2(sink) + dP * share .* qr;
        r = solve_hour(sys, Pd2, Qd2, pl, []);
        if r.converged && min(r.Vm) < 0.5, ok = false; return; end      % reject non-physical roots
        ok = r.converged && all(r.Vm(sys.mon) >= p.vmin - 1e-6) && ...
             all(r.loading(sys.monBr) <= 1 + 1e-6);
    end

info.baseFeasible = feasible(0);
if ~info.baseFeasible
    atc = 0; return
end
lo = 0;  hi = p.atc.maxMW;
if feasible(hi)
    atc = hi; return
end
for k = 1:p.atc.nBisect
    mid = (lo + hi) / 2;
    if feasible(mid), lo = mid; else, hi = mid; end
end
atc = lo;
end
