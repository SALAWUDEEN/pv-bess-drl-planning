function res = solve_hour(sys, Pd, Qd, pl, V0)
%SOLVE_HOUR  Power flow for one hour. All scheduled generators share the net demand
%   (demand less plant output) in proportion to their published schedule; the slack
%   also covers the losses. res.Pconv is the total conventional generation.
%   pl : plant injection ([] for none): bus, P, Qcap, voltCtrl, vset.
if nargin < 5, V0 = []; end
mpc = sys.mpc;
mpc.bus(:, 3) = Pd;
mpc.bus(:, 4) = Qd;
Ppl = 0;  if ~isempty(pl), Ppl = pl.P; end
net = sum(Pd) - Ppl;
mpc.gen(:, 2) = mpc.gen(:, 2) * net / sum(mpc.gen(:, 2));
if ~isempty(pl)
    b = pl.bus;
    mpc.bus(b, 3) = mpc.bus(b, 3) - pl.P;
    if pl.voltCtrl && pl.Qcap > 1e-3           % volt-VAR droop of the plant inverters
        if ~isfield(mpc, 'svc'), mpc.svc = zeros(0, 5); end
        mpc.svc(end + 1, :) = [b pl.Qcap -pl.Qcap pl.vset pl.droop];
    end
end
opts = struct('enforceQlim', true, 'Ybus', sys.Ybus, 'Yf', sys.Yf, 'Yt', sys.Yt);
if ~isempty(V0), opts.V0 = V0; end
res = ac_powerflow(mpc, opts);
if ~isempty(V0) && (~res.converged || min(res.Vm) < 0.7)   % avoid low-voltage roots
    opts = rmfield(opts, 'V0');
    res = ac_powerflow(mpc, opts);
end
res.Pconv = net + res.lossMW;
end
