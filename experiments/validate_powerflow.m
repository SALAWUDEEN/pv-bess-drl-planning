function validate_powerflow()
%VALIDATE_POWERFLOW  Compare the Newton-Raphson solver with MATPOWER on the three networks,
%   and the compiled core (if it was built) with the MATLAB version.
setup_paths;
for n = {'case_ng50', 'case_rts24', 'case_ieee57'}
    mpc = feval(n{1});  r = ac_powerflow(mpc, struct('enforceQlim', false));
    m = mpc;  m.bus(:, 4) = m.bus(:, 4) - r.Qsvc;      % voltage-dependent shunts as fixed injections
    q = runpf(mpc_convert(m, 'to_matpower'), mpoption('verbose', 0, 'out.all', 0));
    dV = max(abs(r.Vm - q.bus(:, 8)));  dL = abs(r.lossMW - sum(real(get_losses(q))));
    a = ac_powerflow(mpc, struct('enforceQlim', true));
    b = ac_powerflow(mpc, struct('enforceQlim', true, 'noMex', true));
    dC = max(abs(a.V - b.V));
    fprintf('%-12s against MATPOWER: voltage %.1e p.u., losses %.1e MW; compiled core: %.1e p.u.\n', n{1}, dV, dL, dC);
    assert(r.converged && q.success && dV < 1e-6 && dL < 1e-4 && dC < 1e-6, 'The power flow check failed for %s.', n{1});
end
end
