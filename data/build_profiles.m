function prof = build_profiles(p)
%BUILD_PROFILES  Hourly solar, temperature, PV, load and tariff series for one year.
%   Uses the hourly NASA POWER file, which is downloaded if it is missing.
%   Short gaps are interpolated; hours in longer gaps are counted in flaggedHours.
if ~isfile(p.data.nasaFile), fetch_nasa_power(p); end
tbl = readtable(p.data.nasaFile);
G = tbl.G_Wm2(:);  Ta = tbl.T2M_C(:);
assert(numel(G) >= 8760, 'The weather file must hold one full year of hourly values.');
G = G(1:8760);  Ta = Ta(1:8760);
[G, nG] = fill_gaps(G, 3);  [Ta, nT] = fill_gaps(Ta, 3);
prof.source = 'NASA POWER';
prof.flaggedHours = nG + nT;
G = max(G, 0);
[pvpu, Tc] = pv_output(1, G, Ta, p);

prof.G = G;  prof.Ta = Ta;  prof.Tc = Tc;
prof.pvpu = pvpu;                       % MW per MWp (AC)
prof.loadpu = synth_load(p);            % 8760 x 3
prof.hod = mod((0:8759)', 24);
prof.doy = floor((0:8759)' / 24) + 1;
prof.tariff = tariff_of_hour(prof.hod, p);
prof.nDays = 365;
end

function [x, nFlag] = fill_gaps(x, maxGap)
bad = isnan(x);
nFlag = 0;
if ~any(bad), return; end
lbl = bwlabel_1d(bad);
for k = 1:max(lbl)
    idx = find(lbl == k);
    if numel(idx) > maxGap, nFlag = nFlag + numel(idx); end
end
t = (1:numel(x))';
x(bad) = interp1(t(~bad), x(~bad), t(bad), 'linear', 'extrap');
end

function lbl = bwlabel_1d(b)
lbl = zeros(size(b));
d = diff([0; b(:)]);
starts = find(d == 1);
for k = 1:numel(starts)
    i = starts(k);
    while i <= numel(b) && b(i), lbl(i) = k; i = i + 1; end
end
end
