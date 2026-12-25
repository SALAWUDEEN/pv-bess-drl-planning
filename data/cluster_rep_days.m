function rep = cluster_rep_days(prof, sys, K, p)
%CLUSTER_REP_DAYS  Representative days by k-means on daily PV and load profiles.
%   Each cluster is represented by its medoid day, weighted
%   by the number of days it stands for. The annual peak-load day is always kept
%   (weight 1) so that worst-case voltage and ATC are captured.
nD = prof.nDays;
pv = reshape(prof.pvpu(1:24 * nD), 24, nD)';
cw = accumarray(sys.cls(sys.cls > 0), sys.PdPeak(sys.cls > 0), [3 1])';
X = pv;
tot = zeros(nD, 24);
for c = 1:3
    Lc = reshape(prof.loadpu(1:24 * nD, c), 24, nD)';
    X = [X Lc]; %#ok<AGROW>
    tot = tot + cw(c) * Lc;
end
Xn = (X - mean(X)) ./ max(std(X), 1e-9);
rs = RandStream('mt19937ar', 'Seed', p.seed + 3);
[idx, C] = kmeans(Xn, K, 'Replicates', 5, 'Options', statset('Streams', rs));
days = zeros(K, 1);  w = zeros(K, 1);
for k = 1:K
    members = find(idx == k);
    [~, j] = min(sum((Xn(members, :) - C(k, :)).^2, 2));
    days(k) = members(j);
    w(k) = numel(members);
end
[~, pk] = max(max(tot, [], 2));
if ~ismember(pk, days)
    kc = idx(pk);
    w(kc) = w(kc) - 1;
    days(end + 1) = pk;  w(end + 1) = 1;
end
rep.days = days;
rep.w = w;                          % days per year represented
rep.peakDay = pk;
[~, rep.peakHour] = max(tot(pk, :));
end
