function fetch_nasa_power(p)
%FETCH_NASA_POWER  Download one year of hourly all-sky irradiance and 2 m air
%   temperature for the study site from the public NASA POWER API and save it to
%   p.data.nasaFile (CSV with columns G_Wm2, T2M_C). Requires internet access.
%   Run once:  p = planning_params('case_ng50'); fetch_nasa_power(p)
url = sprintf(['https://power.larc.nasa.gov/api/temporal/hourly/point?' ...
    'parameters=ALLSKY_SFC_SW_DWN,T2M&community=RE&longitude=%.4f&latitude=%.4f' ...
    '&start=%d0101&end=%d1231&format=JSON&time-standard=LST'], ...
    p.data.lon, p.data.lat, p.data.year, p.data.year);
data = webread(url, weboptions('Timeout', 120));
prm = data.properties.parameter;
keys = fieldnames(prm.ALLSKY_SFC_SW_DWN);          % e.g. x2023010100
G = cellfun(@(k) prm.ALLSKY_SFC_SW_DWN.(k), keys);
T = cellfun(@(k) prm.T2M.(k), keys);
stamp = erase(keys, 'x');
% drop 29 Feb if present, keep 8760 h
isLeap = startsWith(extractAfter(stamp, 4), '0229');
G = G(~isLeap);  T = T(~isLeap);  stamp = stamp(~isLeap);
G(G < 0) = NaN;  T(T < -50) = NaN;               % NASA fill value -999
tbl = table(stamp, G, T, 'VariableNames', {'stamp', 'G_Wm2', 'T2M_C'});
writetable(tbl, p.data.nasaFile);
fprintf('Saved %d hours to %s\n', height(tbl), p.data.nasaFile);
end
