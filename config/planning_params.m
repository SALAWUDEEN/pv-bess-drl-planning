function p = planning_params(net)
%PLANNING_PARAMS  All model, cost and algorithm settings of one network.
%   net: 'case_ng50', 'case_rts24' or 'case_ieee57'. Every network uses the same weather,
%   load shapes, prices and algorithm settings, so only the network differs.
%   Costs are indicative published figures; replace them with project data if available.
root = fileparts(fileparts(mfilename('fullpath')));
p.root = root;  p.net = net;
p.seed = 2026;
p.baseMVA = 100;
p.dt = 1;                                % h, time step
mpc = feval(net);
p.vmin = mpc.vmin;  p.vmax = mpc.vmax;   % voltage limits of the network, p.u.
p.out.dir = fullfile(root, 'results', net);

% ---------------- Weather (NASA POWER) ----------------
p.data.lat = 10.29;  p.data.lon = 11.17;  p.data.year = 2023;      % Gombe, north-east Nigeria
p.data.nasaFile = fullfile(root, 'data', 'nasa_power_gombe.csv');

% ---------------- PV ----------------
p.pv.gamma  = -0.0037;                   % 1/degC, power temperature coefficient
p.pv.etaInv = 0.97;                      % inverter efficiency
p.pv.NOCT   = 45;                        % degC
p.pv.derate = 0.95;                      % soiling, mismatch, wiring
p.pv.capex  = 0.60e6;                    % US$/MWp
p.pv.omPerMW = 10e3;                     % US$/MWp/yr

% ---------------- Lithium-ion battery ----------------
p.bess.capexP = 120e3;                   % US$/MW
p.bess.capexE = 230e3;                   % US$/MWh
p.bess.residFrac = 0.10;                 % residual value, fraction of capexE
p.bess.etaC = 0.95;  p.bess.etaD = 0.95;
p.bess.socMin = 0.10;  p.bess.socMax = 0.90;  p.bess.soc0 = 0.50;
p.bess.omPerMW = 8e3;                    % US$/MW/yr
p.bess.omPerMWh = 2e3;                   % US$/MWh/yr
p.bess.Nref = 4500;  p.bess.kp = 1.1;    % cycle life N(DoD) = Nref * DoD^-kp
p.bess.calFadePerYear = 0.015;           % calendar fade per year at Tref and 50 % SOC
p.bess.Ea = 24.5e3;                      % J/mol, activation energy
p.bess.Tref = 25;  p.bess.Tbatt = 30;    % degC
p.bess.kSOC = 0.8;                       % SOC stress factor
p.bess.EOL = 0.80;                       % end of life (state of health)
p.bess.minEP = 2;  p.bess.maxEP = 6;     % storage duration, h
p.bess.degAware = true;                  % ageing cost included in the objective
% plant inverters
p.bess.invOversize = 1.1;                % MVA per MW of PV and battery
p.bess.voltControl = true;  p.bess.vset = 1.00;
p.bess.qFrac = 0.33;  p.bess.droop = 0.05;                         % volt-VAR support

% ---------------- Economics ----------------
p.econ.tariffBands  = [45 75 140];       % US$/MWh, off-peak / standard / peak
p.econ.offPeakHours = [0:5 22 23];
p.econ.peakHours    = 18:21;
p.econ.cLoss   = 80;                     % US$/MWh of losses
p.econ.lambdaV = 5e4;                    % US$ per p.u. of voltage violation per bus-hour
p.econ.r = 0.10;  p.econ.Y = 20;         % discount rate, project life (years)
p.econ.budget = 150e6;                   % US$
p.econ.battCostDecline = 0.03;           % per year, for replacements
p.econ.capacityPayment = 0;              % US$/MW/yr

% ---------------- Planning problem ----------------
p.req.powerFrac = 0.20;                  % storage rule: battery MW >= 20 % of PV MW
p.scen.planningPV = 0;                   % background PV, fraction of the area demand
p.rep.K = 8;                             % representative days (the peak day is added)
p.screen.nKeep = 4;                      % candidate sites kept by the screening
p.screen.dP = 10;  p.screen.dQ = 10;     % MW, MVAr
p.atc.maxMW = 800;  p.atc.nBisect = 12;  p.atc.floorMW = 100;

% ---------------- Dispatch ----------------
p.rule.pvFrac = 0.30;                    % charge when the PV forecast exceeds 30 % of the rating
p.rule.vLow = 0.97;                      % discharge below this plant-bus voltage
p.rule.socNight = 0.50;                  % off-peak charging target
p.rl.pvForecastErr = 0.10;               % standard deviation of the PV forecast error
p.dp.nSOC = 101;  p.dp.nAct = 41;        % grids of the dynamic programming benchmark

% ---------------- Optimisers ----------------
p.pso.nParticles = 30;  p.pso.nIter = 40;
p.pso.wMax = 0.9;  p.pso.wMin = 0.4;  p.pso.c1 = 2.0;  p.pso.c2 = 2.0;  p.pso.vmaxFrac = 0.2;
p.pso.lb = [1 0 0 0];  p.pso.ub = [NaN 250 150 600];               % site, PV MW, battery MW, MWh
p.pso.weights = [0.25 0.25 0.25 0.25];   % objective weights (used by every method)
p.pso.penalty = 5;                       % penalty weight (used by every method)
p.ga.pop = 30;  p.ga.nGen = 43;
p.ga.pc = 0.8;  p.ga.pm = 0.02;  p.ga.nElite = 2;  p.ga.tour = 2;
p.bo.nEval = 100;  p.bo.nSeed = 10;
end
