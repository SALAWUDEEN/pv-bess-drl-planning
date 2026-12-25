function [dCyc, dCal, cycles] = soh_degradation(soc, hours, p, Tbatt)
%SOH_DEGRADATION  State-of-health loss over a SOC trajectory:
%   SOH(t+1) = SOH(t) - dSOH_cyc - dSOH_cal
%   Cycle ageing: rainflow-counted cycles of depth DoD_i each consume
%   (1 - SOH_EOL)/N(DoD_i) of life (Miner's rule).
%   Calendar ageing: k_cal * time * Arrhenius(T) * exp(kSOC*(mean SOC - 0.5)).
if nargin < 4 || isempty(Tbatt), Tbatt = p.bess.Tbatt; end
soc = soc(:);
fade = 1 - p.bess.EOL;
dCyc = 0;  cycles = zeros(0, 2);
if numel(soc) > 2 && range(soc) > 1e-6
    if exist('rainflow', 'file') == 2
        c = rainflow(soc);                 % [count range mean start end]
        cycles = c(:, 1:2);
    else
        cycles = halfcycles(soc);
    end
    k = cycles(:, 2) > 1e-4;
    dCyc = sum(cycles(k, 1) .* fade ./ cycle_life(cycles(k, 2), p));
end
R = 8.314;
arr = exp(-p.bess.Ea / R * (1 / (Tbatt + 273.15) - 1 / (p.bess.Tref + 273.15)));
dCal = p.bess.calFadePerYear * (hours / 8760) * arr * exp(p.bess.kSOC * (mean(soc) - 0.5));
end

function c = halfcycles(x)
% fallback when Signal Processing Toolbox is absent: each reversal is a half cycle
d = diff(x);  d(d == 0) = [];
tp = [x(1); x(find(diff(sign(diff(x))) ~= 0) + 1); x(end)];
r = abs(diff(tp));
c = [0.5 * ones(numel(r), 1) r];
end
