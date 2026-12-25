function [Q, dQ] = svc_q(svc, Vm, nb)
%SVC_Q  Reactive injection (p.u.) of voltage-dependent shunt devices and its slope.
%   svc = [bus Qmax Qmin Vmid half-band]: Qmax below the band, Qmin above it, linear inside.
Q = zeros(nb, 1);  dQ = zeros(nb, 1);
if isempty(svc), return; end
b = svc(:, 1);  h = svc(:, 5);
x = (Vm(b) - svc(:, 4)) ./ h;
s = (svc(:, 3) - svc(:, 2)) / 2;
Q  = accumarray(b, (svc(:, 2) + svc(:, 3)) / 2 + s .* min(max(x, -1), 1), [nb 1]);
dQ = accumarray(b, s ./ h .* (abs(x) < 1), [nb 1]);
end
