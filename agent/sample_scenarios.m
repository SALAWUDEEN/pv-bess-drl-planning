function sc = sample_scenarios(n, rs, cond)
%SAMPLE_SCENARIOS  n x 6 scenario matrix (uniform) for one network condition.
R = scenario_ranges();
sc = struct('u', num2cell(R.lo + rand(rs, n, 6) .* (R.hi - R.lo), 2), 'cond', cond);
end
