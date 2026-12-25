function mpc = case_ieee57()
%CASE_IEEE57  IEEE 57-bus test system, data from MATPOWER 8.0. The case has no base
%   voltages and no branch ratings; none are assumed, so its transfer limit is voltage.
m = loadcase('case57');
mpc = mpc_convert(m, 'from_matpower');
mpc.bus(:, 9) = 138;                      % label only; the study is in per unit
mpc.busName = arrayfun(@(k) sprintf('Bus %d', k), 1:57, 'UniformOutput', false);
mpc.gridBus = 1;
f = @(a, b) find(mpc.branch(:, 1) == a & mpc.branch(:, 2) == b, 1);
mpc.contA = f(1, 15);  mpc.contB = f(13, 49);
mpc.contNames = {'line 1-15', 'transformer 13-49'};
mpc.areaBus = [10 13 14 15 16 17 47 49 50 51];
mpc.candidatePool = [10 13 14 15 16 17 47 49];
mpc.vmin = 0.94;  mpc.vmax = 1.06;        % limits of the published case
mpc.loadClass = cyc_class(mpc);
mpc.title = 'IEEE 57-bus';
end
