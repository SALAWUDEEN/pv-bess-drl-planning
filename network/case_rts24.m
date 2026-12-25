function mpc = case_rts24()
%CASE_RTS24  IEEE Reliability Test System (24-bus), data from MATPOWER 8.0.
m = loadcase('case24_ieee_rts');
mpc = mpc_convert(m, 'from_matpower');
mpc.busName = arrayfun(@(k) sprintf('Bus %d', k), 1:24, 'UniformOutput', false);
mpc.gridBus = 13;
f = @(a, b) find(mpc.branch(:, 1) == a & mpc.branch(:, 2) == b, 1);
mpc.contA = f(15, 24);  mpc.contB = f(10, 12);
mpc.contNames = {'line 15-24', 'transformer 10-12'};
mpc.areaBus = [3 4 5 6 8 9 10];           % importing 138 kV area
mpc.candidatePool = [3 4 5 6 8 9 10 24];
mpc.vmin = 0.95;  mpc.vmax = 1.05;
mpc.loadClass = cyc_class(mpc);
mpc.title = 'IEEE RTS 24-bus';
end
