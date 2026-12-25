function mpc = case_ng50()
%CASE_NG50  Existing Nigerian 50-bus 330 kV grid.
%   Source: N. S. Ugwuanyi, I. O. Ozioko, N. C. Ugwoke, "Dataset for the Nigerian
%   50-Bus 330 kV Power Grid", Zenodo, 2024, doi:10.5281/zenodo.12091189 (CC BY 4.0).
%   Changes made here:
%   * The published column "B/2 (S)" equals X/(R^2+X^2), i.e. the SERIES susceptance,
%     so it is not used as charging. Charging is estimated from the line length,
%     length = X / 0.331 ohm/km (the per-km value implied by the dataset's 0.5 km
%     Fakun-Kainji entry), with 3.46 uS/km (typical twin-conductor 330 kV line).
%   * Shunt reactors are not in the dataset. The installed 330 kV reactors and the Kano
%     (Kumbotso) capacitors are taken from the JICA Study Team power system master plan,
%     Tables 7-1.1 and 7-1.2. Switchable units are modelled as reactive absorption
%     (or supply) that varies linearly with voltage over 0.98-1.02 p.u.
%   * Voltage limits 0.85-1.05 p.u.: Nigerian Grid Code, 330 kV, normal operation.
%   * No ratings are published: 777 MVA per circuit (twin Bison) is assumed.
%   * Slack: Egbin (bus 7), the largest thermal station of the south-west.
mpc.baseMVA = 100;  Zb = 330^2 / 100;
% bus  type(1 PQ, 2 PV)  Pd  Qd  Pg   loadClass(1 res, 2 com, 3 mixed)
D = {1 'Jebba GS' 2 0 0 403 0; 2 'Kainji GS' 2 0 0 288 0; 3 'Shiroro' 2 0 0 500 0
 4 'Ayede' 1 223 167 0 3; 5 'Ikeja West' 1 515 384 0 3; 6 'Aja' 1 97.2 73 0 2
 7 'Egbin' 3 0 0 513 0; 8 'Ajaokuta' 1 98 73 0 3; 9 'Benin' 1 310 122 0 1
 10 'Lokoja' 1 243 122 0 1; 11 'Akangba' 1 165 123 0 2; 12 'Sapele' 2 0 0 160 0
 13 'Aladja' 1 81 56.7 0 3; 14 'Delta' 2 40.66 14.58 460 1; 15 'Alaoji GS' 2 0 0 250 0
 16 'New Haven' 1 146 105 0 1; 17 'Ugwuaji' 1 32 21 0 1; 18 'Makurdi' 1 68 41 0 1
 19 'Ikot Ekpene' 1 260.01 130 0 1; 20 'Afam' 2 0 0 400 0; 21 'Oshogbo' 1 162 122 0 1
 22 'Onitsha' 1 149.04 108.54 0 2; 23 'Omotosho' 2 0 0 165 0; 24 'Odukpani' 2 0 0 260 0
 25 'Alagbon' 1 56.7 34.83 0 2; 26 'Damaturu' 1 41 16 0 1; 27 'Gombe' 1 260 138 0 1
 28 'Maiduguri' 1 8 4.1 0 1; 29 'Ganmo' 1 122 73 0 1; 30 'Jos' 1 57 41 0 1
 31 'Yola' 1 81 41 0 1; 32 'Gwagwalada' 1 122 57 0 1; 33 'Sakete' 1 41 16 0 3
 34 'Fakun' 1 10 3.3 0 1; 35 'Kaduna' 1 16 10 0 3; 36 'Birnin Kebbi' 1 119 69 0 1
 37 'Katampe' 1 235 118 0 2; 38 'Okpai' 2 0 0 350 0; 39 'Jebba TS' 1 0 0 0 0
 40 'Kano' 1 195 105 0 3; 41 'Olorunsogo' 2 16.2 8 196 1; 42 'Ihovbor' 2 0 0 270 0
 43 'Okearo' 1 178 57 0 3; 44 'Adiabor' 1 114 73 0 1; 45 'Geregu' 2 0 0 531 0
 46 'Alaoji TS' 1 194.4 81 0 3; 47 'Lafia' 1 12.3 4.05 0 1; 48 'Asaba' 1 1.6 24 0 1
 49 'Lekki' 1 8.1 1.62 0 2; 50 'Kainji TS' 1 10 2.4 0 1};
L = [2 36 12.09 102.6;2 39 3.159 26.811;2 39 3.159 26.811;1 39 .315 2.424;1 39 .315 2.424
3 39 9.516 80.764;3 39 9.516 80.764;21 39 6.123 51.967;21 39 6.123 51.967;29 39 3.393 28.797
21 29 2.730 23.170;4 21 4.485 38.065;5 21 9.828 83.412;21 42 8.814 74.805;9 42 .195 1.655
30 35 7.683 65.207;27 30 10.335 87.715;35 40 8.970 76.130;35 3 3.744 31.766;35 3 3.744 31.766
3 37 5.674 43.632;32 3 4.680 39.720;32 37 1.560 13.240;5 7 2.443 18.786;7 43 2.176 18.469
7 43 2.176 18.469;5 43 1.088 9.235;5 43 1.088 9.235;5 11 .6762 5.739;5 11 .6762 5.739
5 23 6.304 48.480;5 41 3.034 23.331;5 33 2.730 23.170;4 41 2.340 19.860;7 9 8.502 72.158
8 9 7.995 67.855;8 9 7.995 67.855;9 22 5.343 45.347;9 22 5.343 45.347;9 23 4.680 39.720
9 12 2.028 17.212;9 12 2.028 17.212;9 12 2.028 17.212;12 13 2.457 20.853;34 50 .0195 .1655
39 42 3.393 28.797;8 45 .195 1.655;8 45 .195 1.655;22 38 2.184 18.536;25 49 1.014 8.606
9 14 2.053 17.427;16 22 3.744 31.776;22 38 2.184 18.536;22 38 2.184 18.536;22 46 5.382 45.678
20 46 1.123 9.533;20 46 1.123 9.533;6 7 .552 4.242;6 7 .552 4.242;8 10 1.482 12.578
8 10 1.482 12.578;10 32 6.240 52.960;10 32 6.240 52.960;16 17 .273 2.317;16 17 .273 2.317
24 44 .690 5.859;24 44 .690 5.859;20 19 2.457 20.853;20 19 2.457 20.853;19 46 2.145 18.205
19 46 2.145 18.205;19 17 6.440 23.859;19 17 6.440 23.859;19 17 6.440 23.859;19 17 6.440 23.859
27 31 9.360 79.440;9 48 5.360 45.347;22 48 .799 6.785;47 30 7.215 61.235;47 30 7.215 61.235
17 18 .273 2.314;17 18 .273 2.314;6 49 .468 3.972;6 25 1.014 8.606;15 46 .195 1.655
15 46 .195 1.655;19 24 1.443 12.247;19 24 1.443 12.247;5 9 11.032 84.840;13 14 1.248 10.592
26 27 6.240 52.960;26 28 10.140 86.060;47 18 3.939 33.431;47 18 3.939 33.431;2 50 .0183 .1556;2 50 .0183 .1556];
assert(size(L, 1) == 96 && size(D, 1) == 50);
id = cell2mat(D(:, 1));  assert(isequal(id, (1:50)'));
ty = cell2mat(D(:, 3));  Pd = cell2mat(D(:, 4));  Qd = cell2mat(D(:, 5));  Pg = cell2mat(D(:, 6));
mpc.bus = [id ty Pd Qd zeros(50, 2) ones(50, 1) zeros(50, 1) 330 * ones(50, 1) 1.05 * ones(50, 1) 0.95 * ones(50, 1)];
g = find(ty > 1);
mpc.gen = [g Pg(g) zeros(numel(g), 1) 900 * ones(numel(g), 1) -900 * ones(numel(g), 1) 1.05 * ones(numel(g), 1) ones(numel(g), 1)];
% installed 330 kV shunt devices: bus, reactor MVAr, capacitor MVAr
R = [40 75 100; 27 100 0; 31 75 0; 35 75 0; 30 75 0; 39 150 0; 9 150 0; 46 75 0; 5 150 0; 37 75 0; 18 75 0; 22 75 0; 43 75 0; ...
     26 75 0; 28 75 0];                    % last two (Damaturu, Maiduguri): ASSUMED, not in the JICA table
m = size(R, 1);
mpc.svc = [R(:, 1) R(:, 3) -R(:, 2) ones(m, 1) 0.02 * ones(m, 1)];   % bus Qmax Qmin Vmid half-band
mpc.bus(21, 6) = -75;                     % Oshogbo reactor is not switchable
n = size(L, 1);
km = L(:, 4) / 0.331;

mpc.branch = [L(:, 1:2) L(:, 3:4) / Zb km * 3.46e-6 * Zb 777 * ones(n, 1) zeros(n, 2) ones(n, 1)];
mpc.km = km;
mpc.busName = D(:, 2)';
mpc.loadClass = cell2mat(D(:, 7))';
mpc.gridBus = 7;
is = @(a, b) find((L(:, 1) == a & L(:, 2) == b) | (L(:, 1) == b & L(:, 2) == a), 1);
mpc.contA = is(47, 30);                   % one Lafia-Jos circuit
mpc.contB = is(30, 35);                   % Kaduna-Jos line
mpc.contNames = {'Lafia-Jos (one circuit)', 'Kaduna-Jos'};
mpc.areaBus = [26 27 28 30 31];           % north-east region
mpc.candidatePool = [26 27 28 30 31 47 35 40];
mpc.vmin = 0.85;  mpc.vmax = 1.05;
mpc.title = 'Nigerian 50-bus 330 kV';
end
