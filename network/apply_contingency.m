function sysC = apply_contingency(sys, cond)
%APPLY_CONTINGENCY  System with an N-1 outage: 'normal' | 'N-1 A' | 'N-1 B'.
sysC = sys;  sysC.name = cond;
switch cond
    case 'normal', return
    case 'N-1 A', br = sys.mpc.contA;
    case 'N-1 B', br = sys.mpc.contB;
    otherwise, error('Unknown condition %s', cond);
end
sysC.mpc.branch(br, 9) = 0;
[sysC.Ybus, sysC.Yf, sysC.Yt] = make_ybus(sysC.mpc);
end
