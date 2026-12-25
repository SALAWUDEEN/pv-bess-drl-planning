function [V, conv, it, type] = pf_core(Y, Sg, Sd, type, V0, Qmax, Qmin, vg, svc, base, tol, maxIt, qlim) %#codegen
%PF_CORE  Newton-Raphson power flow with generator reactive limits (compiled to MEX).
%   Same algorithm as ac_powerflow/nr_solve/svc_q; plain loops for code generation.
%   svc rows: bus, Qmax, Qmin (p.u.), Vmid, half-band.
nb = size(Y, 1);
type0 = type;  at = zeros(nb, 1);  nSw = zeros(nb, 1);
V = V0;  conv = false;  it = 0;
for pass = 1:40
    pvpq = [find(type == 2); find(type == 1)];  pq = find(type == 1);
    n1 = numel(pvpq);  n2 = numel(pq);
    Sbus = (Sg - Sd) / base;
    V = V0;  Va = angle(V);  Vm = abs(V);
    [F, I] = mism(Y, V, Sbus, svc, pvpq, pq);
    it = 0;  conv = max(abs(F)) < tol;
    while ~conv && it < maxIt
        it = it + 1;
        [~, dQ] = sq(svc, Vm, nb);
        J = zeros(n1 + n2);
        for c = 1:n1
            k = pvpq(c);
            for r = 1:n1
                i = pvpq(r);  x = V(i) * conj(Y(i, k) * V(k));
                J(r, c) = imag(x);                     % real(-1j*x)
                if i == k, J(r, c) = J(r, c) + real(1j * V(k) * conj(I(k))); end
            end
            for r = 1:n2
                i = pq(r);  x = V(i) * conj(Y(i, k) * V(k));
                J(n1 + r, c) = -real(x);               % imag(-1j*x)
                if i == k, J(n1 + r, c) = J(n1 + r, c) + imag(1j * V(k) * conj(I(k))); end
            end
        end
        for c = 1:n2
            k = pq(c);  u = V(k) / Vm(k);
            for r = 1:n1
                i = pvpq(r);  x = V(i) * conj(Y(i, k) * u);
                J(r, n1 + c) = real(x);
                if i == k, J(r, n1 + c) = J(r, n1 + c) + real(conj(I(k)) * u); end
            end
            for r = 1:n2
                i = pq(r);  x = V(i) * conj(Y(i, k) * u);
                J(n1 + r, n1 + c) = imag(x);
                if i == k, J(n1 + r, n1 + c) = J(n1 + r, n1 + c) + imag(conj(I(k)) * u) - dQ(k); end
            end
        end
        dx = -(J \ F);
        f0 = norm(F);  a = 1;  Va0 = Va;  Vm0 = Vm;
        while true
            Va = Va0;  Vm = Vm0;
            for r = 1:n1, Va(pvpq(r)) = Va0(pvpq(r)) + a * dx(r); end
            for r = 1:n2, Vm(pq(r)) = Vm0(pq(r)) + a * dx(n1 + r); end
            V = Vm .* exp(1j * Va);
            [F, I] = mism(Y, V, Sbus, svc, pvpq, pq);
            if norm(F) < f0 || a < 0.1, break; end
            a = a / 2;
        end
        if any(~isfinite(F)), break; end
        conv = max(abs(F)) < tol;
    end
    if ~conv || ~qlim, break; end
    Qd = sq(svc, abs(V), nb);
    ch = false;  V0 = V;
    Qg = imag(V .* conj(I)) * base + imag(Sd) - Qd * base;
    for i = 1:nb
        if type(i) == 2 && Qg(i) > Qmax(i) + 1e-6
            Sg(i) = complex(real(Sg(i)), Qmax(i));  at(i) = 1;  type(i) = 1;  ch = true;
        elseif type(i) == 2 && Qg(i) < Qmin(i) - 1e-6
            Sg(i) = complex(real(Sg(i)), Qmin(i));  at(i) = -1;  type(i) = 1;  ch = true;
        elseif nSw(i) < 4 && ((at(i) == 1 && abs(V(i)) > vg(i) + 1e-6) || (at(i) == -1 && abs(V(i)) < vg(i) - 1e-6))
            type(i) = type0(i);  at(i) = 0;  nSw(i) = nSw(i) + 1;  ch = true;
            V0(i) = vg(i) * exp(1j * angle(V(i)));
        end
    end
    if ~ch, break; end
end
end

function [F, I] = mism(Y, V, S, svc, pvpq, pq)
I = Y * V;
Q = sq(svc, abs(V), numel(V));
m = V .* conj(I) - S - 1j * Q;
F = [real(m(pvpq)); imag(m(pq))];
end

function [Q, dQ] = sq(svc, Vm, nb)
Q = zeros(nb, 1);  dQ = zeros(nb, 1);
for k = 1:size(svc, 1)
    b = svc(k, 1);  h = svc(k, 5);  x = (Vm(b) - svc(k, 4)) / h;  s = (svc(k, 3) - svc(k, 2)) / 2;
    Q(b) = Q(b) + (svc(k, 2) + svc(k, 3)) / 2 + s * min(max(x, -1), 1);
    if abs(x) < 1, dQ(b) = dQ(b) + s / h; end
end
end
