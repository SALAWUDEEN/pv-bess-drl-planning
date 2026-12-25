function d = decode_design(x, cand)
%DECODE_DESIGN  Particle -> design. The bus index is discrete (rounded to the
%   nearest screened candidate); PV MWp, BESS MW and MWh are continuous.
k = min(max(round(x(1)), 1), numel(cand));
d.bus = cand(k);
d.busIdx = k;
d.Ppv = x(2);
d.Pbess = x(3);
d.Ebess = x(4);
end
