function S = set_outage(S, br)
%SET_OUTAGE  Setup with one branch out of service (br = 0: intact).
if br == 0, return; end
S.sys.mpc.branch(br, 9) = 0;
[S.sys.Ybus, S.sys.Yf, S.sys.Yt] = make_ybus(S.sys.mpc);
end
