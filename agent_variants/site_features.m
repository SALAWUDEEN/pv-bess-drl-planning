function f = site_features(S, sc)
%SITE_FEATURES  Three low-dimensional topology indicators per candidate site (12 values):
%   (1) electrical distance to the slack bus relative to the intact network,
%   (2) voltage of the site at the peak hour without the plant,
%   (3) DC (PTDF) hosting margin: MW that can be injected before a branch reaches its rating.
sys = apply_contingency(S.sys, sc.cond);  m = sys.mpc;  nb = sys.nb;  cand = S.scr.keep;
[X, H] = dc(m, nb);  X0 = dc(S.mpc0, nb);  p = S.p;
day = get_day(S.prof, S.rep.peakDay, p);  t = S.rep.peakHour;
[Pd, Qd] = hour_loads(sys, day.loadpu(t, :), day.pvpu(t), sc.u(1));
r = solve_hour(sys, Pd, Qd, [], []);
ld = r.loading(:);  rate = m.branch(:, 6);  ok = m.branch(:, 9) > 0 & rate > 0 & rate < 9000;
f = zeros(3, numel(cand));
for i = 1:numel(cand)
    c = cand(i);  host = 500;
    if any(ok), host = min([500; rate(ok) .* max(1 - ld(ok), 0) ./ max(abs(H(ok, c)), 1e-3)]); end
    f(:, i) = [2 * (X(c) / max(X0(c), 1e-6) - 1); 10 * (abs(r.V(c)) - 1); host / 250 - 1];
end
f = max(min(f(:), 3), -3);
end
function [X, H] = dc(m, nb)
b = m.branch;  k = b(:, 9) > 0;  y = zeros(size(b, 1), 1);  y(k) = 1 ./ b(k, 4);  nl = numel(y);
C = sparse([1:nl 1:nl], [b(:, 1); b(:, 2)], [ones(nl, 1); -ones(nl, 1)], nl, nb);
Bf = spdiags(y, 0, nl, nl) * C;  B = C' * Bf;  o = setdiff(1:nb, m.gridBus);
Z = zeros(nb);  Z(o, o) = inv(full(B(o, o)));  X = diag(Z);  H = Bf * Z;
end
