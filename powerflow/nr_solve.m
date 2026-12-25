function [V, converged, iter] = nr_solve(Ybus, Sbus, V0, ref, pv, pq, tol, maxIt, svc) %#ok<INUSL>
%NR_SOLVE  Newton-Raphson AC power flow in polar form, with optional
%   voltage-dependent shunt devices (svc_q) included in the Jacobian.
if nargin < 9, svc = []; end
Ybus = full(Ybus);
V = V0;  Va = angle(V);  Vm = abs(V);  nb = numel(V);
pvpq = [pv; pq];  n1 = numel(pvpq);  n2 = numel(pq);
j1 = 1:n1;  j2 = n1 + (1:n2);
F = mismatch(V);
converged = norm(F, inf) < tol;  iter = 0;
while ~converged && iter < maxIt
    iter = iter + 1;
    [dS_dVm, dS_dVa] = dsbus_dv(Ybus, V);
    if ~isempty(svc)
        [~, dQ] = svc_q(svc, Vm, nb);
        dS_dVm(1:nb + 1:end) = dS_dVm(1:nb + 1:end) - 1j * dQ.';
    end
    J = [real(dS_dVa(pvpq, pvpq)) real(dS_dVm(pvpq, pq));
         imag(dS_dVa(pq,   pvpq)) imag(dS_dVm(pq,   pq))];
    dx = -(J \ F);
    f0 = norm(F);  a = 1;  Va0 = Va;  Vm0 = Vm;
    while true                                 % step halving if the mismatch grows
        Va = Va0;  Vm = Vm0;
        Va(pvpq) = Va0(pvpq) + a * dx(j1);
        Vm(pq)   = Vm0(pq)   + a * dx(j2);
        V = Vm .* exp(1j * Va);
        F = mismatch(V);
        if norm(F) < f0 || a < 0.1, break; end
        a = a / 2;
    end
    if any(~isfinite(F)), break; end
    converged = norm(F, inf) < tol;
end
    function F = mismatch(V)
        S = Sbus;
        if ~isempty(svc), S = S + 1j * svc_q(svc, abs(V), nb); end
        mis = V .* conj(Ybus * V) - S;
        F = [real(mis(pvpq)); imag(mis(pq))];
    end
end

function [dS_dVm, dS_dVa] = dsbus_dv(Ybus, V)
% dense (these networks have at most 57 buses)
n = numel(V);  d = 1:n + 1:n * n;
Ic = conj(Ybus * V);
dS_dVm = V .* conj(Ybus .* (V ./ abs(V)).');
dS_dVm(d) = dS_dVm(d) + (Ic .* V ./ abs(V)).';
dS_dVa = -1j * (V .* conj(Ybus .* V.'));
dS_dVa(d) = dS_dVa(d) + (1j * V .* Ic).';
end