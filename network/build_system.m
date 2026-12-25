function sys = build_system(mpc, p)
%BUILD_SYSTEM  Wrap a case with cached admittance matrices and study definitions.
sys.mpc  = mpc;
sys.name = 'normal';
nb = size(mpc.bus, 1);
sys.nb = nb;
sys.PdPeak = mpc.bus(:, 3);
sys.QdPeak = mpc.bus(:, 4);
sys.cls    = mpc.loadClass(:);
sys.pvBaseMWp = zeros(nb, 1);
sys.areaBus = mpc.areaBus(:);
sys.PdArea  = sum(sys.PdPeak(sys.areaBus));
sys.PdPeakTot = sum(sys.PdPeak);
sys.gridBus = mpc.gridBus;
sys.candPool = mpc.candidatePool(:);
assert(~any(sys.candPool == mpc.gridBus), 'the slack bus cannot be a candidate');
sys.mon   = (1:nb)';                       % every bus and branch is monitored
sys.monBr = (1:size(mpc.branch, 1))';
sys.busName = mpc.busName;
[sys.Ybus, sys.Yf, sys.Yt] = make_ybus(mpc);
end
