function out = mpc_convert(mpc, direction)
%MPC_CONVERT  Convert between this project's compact case format and MATPOWER's.
%   out = mpc_convert(mpcMATPOWER, 'from_matpower')
%   out = mpc_convert(mpcProject,  'to_matpower')
switch direction
    case 'from_matpower'
        out.baseMVA = mpc.baseMVA;
        out.bus    = mpc.bus(:, [1:6 8 9 10 12 13]);
        out.gen    = mpc.gen(:, [1 2 3 4 5 6 8]);
        out.branch = mpc.branch(:, [1:6 9 10 11]);
    case 'to_matpower'
        nb = size(mpc.bus, 1);  ng = size(mpc.gen, 1);  nl = size(mpc.branch, 1);
        b = mpc.bus;
        out.version = '2';
        out.baseMVA = mpc.baseMVA;
        out.bus = [b(:, 1:6) ones(nb, 1) b(:, 7:9) ones(nb, 1) b(:, 10:11)];
        g = mpc.gen;
        out.gen = [g(:, 1:6) 100 * ones(ng, 1) g(:, 7) 9999 * ones(ng, 1) -9999 * ones(ng, 1) zeros(ng, 11)];
        r = mpc.branch;
        out.branch = [r(:, 1:6) r(:, 6) r(:, 6) r(:, 7:9) -360 * ones(nl, 1) 360 * ones(nl, 1)];
    otherwise
        error('direction must be from_matpower or to_matpower');
end
end
