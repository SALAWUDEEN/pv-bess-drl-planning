function R = scenario_ranges()
%SCENARIO_RANGES  Planning conditions the agent is trained on: name, low, high, nominal.
R.names = {'load', 'battCost', 'pvCost', 'tariff', 'budget', 'reqFrac'};
R.lo  = [0.85 0.40 0.70 0.70  60 0.10];
R.hi  = [1.10 1.20 1.20 1.50 200 0.40];
R.nom = [1.00 1.00 1.00 1.00 150 0.20];
end
