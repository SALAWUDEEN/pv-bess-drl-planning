function pool = outage_pool(S)
%OUTAGE_POOL  Branches whose outage may be used in training: every branch except the two
%   test outages (and their parallel circuits), if the network stays connected and all
%   power flows converge at the highest load.
b = S.sys.mpc.branch;  n = size(b, 1);  key = sort(b(:, 1:2), 2);
test = ismember(key, key([S.sys.mpc.contA S.sys.mpc.contB], :), 'rows');  R = scenario_ranges();  u = R.nom;  u(1) = R.hi(1);
pool = [];
for k = find(~test)'
    on = setdiff(1:n, k);
    if max(conncomp(graph(b(on, 1), b(on, 2), [], S.sys.nb))) > 1, continue; end
    c = scenario_context(set_outage(S, k), struct('u', u, 'cond', 'normal'));
    if c.base.nonconv == 0, pool(end + 1) = k; end %#ok<AGROW>
end
end
