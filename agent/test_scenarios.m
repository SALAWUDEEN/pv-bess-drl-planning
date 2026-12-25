function T = test_scenarios()
%TEST_SCENARIOS  Held-out scenarios, never used in training or validation.
rs = RandStream('mt19937ar', 'Seed', 90210);
T = [sample_scenarios(20, rs, 'normal'); sample_scenarios(5, rs, 'N-1 A'); sample_scenarios(5, rs, 'N-1 B')];
end
