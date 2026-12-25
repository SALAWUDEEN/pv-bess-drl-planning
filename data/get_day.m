function day = get_day(prof, d, p, cond)
%GET_DAY  Data for calendar day d (1..365) plus the following 24 h.
%   Forecast errors are drawn from a stream seeded by the day, so every method
%   sees the same forecasts.
if nargin < 4, cond = 'normal'; end
h = mod((d - 1) * 24 + (0:47)', 8760) + 1;
day.d = d;
day.cond = cond;
day.hours = h(1:24);
day.pvpu = prof.pvpu(h);
day.loadpu = prof.loadpu(h, :);
day.tariff = prof.tariff(h);
day.growth = 1;
rs = RandStream('mt19937ar', 'Seed', p.seed * 1000 + d);
day.pvErr = p.rl.pvForecastErr * randn(rs, 48, 1);
end
