function [Ybus, Yf, Yt] = make_ybus(mpc)
%MAKE_YBUS  Bus admittance matrix and branch from/to admittance matrices.
%   Standard pi-model with off-nominal tap on the from side (MATPOWER convention).
%   Bus ids must be 1..nb in order. Out-of-service branches (status 0) contribute nothing.
nb = size(mpc.bus, 1);
br = mpc.branch;
nl = size(br, 1);
stat = br(:, 9);
Ys = stat ./ (br(:, 3) + 1j * br(:, 4));
Bc = stat .* br(:, 5);
tap = ones(nl, 1);
k = br(:, 7) ~= 0;
tap(k) = br(k, 7);
tap = tap .* exp(1j * pi / 180 * br(:, 8));
Ytt = Ys + 1j * Bc / 2;
Yff = Ytt ./ (tap .* conj(tap));
Yft = -Ys ./ conj(tap);
Ytf = -Ys ./ tap;
Ysh = (mpc.bus(:, 5) + 1j * mpc.bus(:, 6)) / mpc.baseMVA;
f = br(:, 1);  t = br(:, 2);
Cf = sparse(1:nl, f, 1, nl, nb);
Ct = sparse(1:nl, t, 1, nl, nb);
Yf = sparse(1:nl, 1:nl, Yff, nl, nl) * Cf + sparse(1:nl, 1:nl, Yft, nl, nl) * Ct;
Yt = sparse(1:nl, 1:nl, Ytf, nl, nl) * Cf + sparse(1:nl, 1:nl, Ytt, nl, nl) * Ct;
Ybus = Cf.' * Yf + Ct.' * Yt + sparse(1:nb, 1:nb, Ysh, nb, nb);
end
