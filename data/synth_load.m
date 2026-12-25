function L = synth_load(p)
%SYNTH_LOAD  Hourly per-unit load profiles (8760 x 3) for residential, commercial
%   and mixed/industrial classes, synthesised from typical daily shapes, weekday/
%   weekend factors, a Nigerian seasonality (cooling peak in the hot dry season) and
%   autocorrelated noise. Each column has an annual peak of 1.
rs = RandStream('mt19937ar', 'Seed', p.seed + 2);
shape = [ ...
 0.55 0.50 0.48 0.47 0.50 0.60 0.72 0.75 0.70 0.65 0.63 0.62 0.62 0.63 0.64 0.66 0.70 0.80 0.92 1.00 0.98 0.90 0.78 0.65; % residential
 0.45 0.43 0.42 0.42 0.44 0.50 0.60 0.75 0.88 0.95 0.98 1.00 0.98 0.97 0.98 0.96 0.90 0.82 0.75 0.70 0.65 0.58 0.52 0.48; % commercial
 0.70 0.68 0.66 0.66 0.68 0.72 0.80 0.86 0.90 0.92 0.93 0.94 0.93 0.93 0.94 0.93 0.92 0.94 0.98 1.00 0.97 0.90 0.82 0.75]'; % mixed
weekend = [1.03 0.72 0.88];
season  = [0.94 0.97 1.00 1.00 0.97 0.93 0.90 0.90 0.92 0.95 0.96 0.94];
nH = 8760;
h = (0:nH - 1)';
doy = floor(h / 24) + 1;
hod = mod(h, 24) + 1;
dow = mod(doy - 1, 7) + 1;           % day 1 = Monday (2023 starts on a Sunday; offset irrelevant)
isWe = dow >= 6;
mon = month_of_doy(doy);
L = zeros(nH, 3);
for c = 1:3
    dayLvl = 1 + 0.03 * randn(rs, 365, 1);
    e = filter(1, [1 -0.9], 0.02 * sqrt(1 - 0.81) * randn(rs, nH, 1) / 0.02) * 0.02;
    f = shape(hod, c) .* season(mon)' .* dayLvl(doy);
    f(isWe) = f(isWe) * weekend(c);
    L(:, c) = f .* (1 + e);
end
L = L ./ max(L, [], 1);
end
