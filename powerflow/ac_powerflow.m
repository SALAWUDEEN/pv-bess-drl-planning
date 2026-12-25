function res = ac_powerflow(mpc, opts)
%ac_powerflow  AC power flow with optional generator reactive-limit enforcement.
%   res = ac_powerflow(mpc, opts)
%   opts.enforceQlim (false), opts.tol (1e-8), opts.maxIt (30),
%   opts.Ybus/Yf/Yt (cached matrices), opts.V0 (warm start).
%   Returns bus voltages, slack generation, branch flows, losses and loadings.
if nargin < 2, opts = struct(); end
tol   = getfield_default(opts, 'tol', 1e-8);
maxIt = getfield_default(opts, 'maxIt', 30);
qlim  = getfield_default(opts, 'enforceQlim', false);

base = mpc.baseMVA;
bus  = mpc.bus;
nb   = size(bus, 1);
if isfield(opts, 'Ybus') && ~isempty(opts.Ybus)
    Ybus = opts.Ybus; Yf = opts.Yf; Yt = opts.Yt;
else
    [Ybus, Yf, Yt] = make_ybus(mpc);
end

gen  = mpc.gen(mpc.gen(:, 7) > 0, :);
gbus = gen(:, 1);
type = bus(:, 2);
Sd = bus(:, 3) + 1j * bus(:, 4);
Sg = accumarray(gbus, gen(:, 2) + 1j * gen(:, 3), [nb 1]);
Qmax = accumarray(gbus, gen(:, 4), [nb 1]);
Qmin = accumarray(gbus, gen(:, 5), [nb 1]);
vg   = accumarray(gbus, gen(:, 6), [nb 1], @max);
hasG = accumarray(gbus, 1, [nb 1]) > 0;

if isfield(opts, 'V0') && numel(opts.V0) == nb && all(isfinite(opts.V0)) && all(abs(opts.V0) > 0.5)
    V0 = opts.V0(:);
else
    V0 = bus(:, 7) .* exp(1j * pi / 180 * bus(:, 8));
end
setV = hasG & (type == 2 | type == 3);
V0(setV) = vg(setV) .* exp(1j * angle(V0(setV)));

V = V0; conv = false; it = 0;
svc = [];  if isfield(mpc, 'svc') && ~isempty(mpc.svc), svc = mpc.svc;  svc(:, 2:3) = svc(:, 2:3) / base; end
persistent hasMex
if isempty(hasMex), hasMex = exist('pf_core_mex', 'file') == 3; end
useMex = hasMex && ~isfield(opts, 'noMex');
if useMex
    sv = svc;  if isempty(sv), sv = zeros(0, 5); end
    [V, conv, it, type] = pf_core_mex(complex(full(Ybus)), complex(Sg), complex(Sd), type, complex(V0), Qmax, Qmin, vg, sv, base, tol, maxIt, logical(qlim));
    ref = find(type == 3);
end
type0 = type;  at = zeros(nb, 1);          % at: +1 held at Qmax, -1 at Qmin, 0 free
nSw = zeros(nb, 1);
for pass = 1:40 * ~useMex
    ref = find(type == 3);  pv = find(type == 2);  pq = find(type == 1);
    Sbus = (Sg - Sd) / base;
    [V, conv, it] = nr_solve(Ybus, Sbus, V0, ref, pv, pq, tol, maxIt, svc);
    if ~conv || ~qlim, break; end
    Sc = V .* conj(Ybus * V) * base;
    Qg = imag(Sc) + imag(Sd) - svc_q(svc, abs(V), nb) * base;
    hi = type == 2 & Qg > Qmax + 1e-6;
    lo = type == 2 & Qg < Qmin - 1e-6;
    % release a unit held at a limit when its voltage is on the wrong side of the
    % set-point (complementarity condition); at most 4 releases per bus
    rel = nSw < 4 & ((at == 1 & abs(V) > vg + 1e-6) | (at == -1 & abs(V) < vg - 1e-6));
    if ~any(hi | lo | rel), break; end
    Sg(hi) = real(Sg(hi)) + 1j * Qmax(hi);  at(hi) = 1;
    Sg(lo) = real(Sg(lo)) + 1j * Qmin(lo);  at(lo) = -1;
    type(hi | lo) = 1;
    type(rel) = type0(rel);  at(rel) = 0;  nSw(rel) = nSw(rel) + 1;
    V0 = V;
    V0(rel) = vg(rel) .* exp(1j * angle(V(rel)));
end
Sc = V .* conj(Ybus * V) * base;
res.V = V;  res.Vm = abs(V);  res.Va = angle(V) * 180 / pi;
res.converged = conv;  res.iterations = it;
res.type = type;
res.Pslack = real(Sc(ref)) + real(Sd(ref));
res.Qsvc   = svc_q(svc, abs(V), nb) * base;
res.Qgen   = imag(Sc) + imag(Sd) - res.Qsvc;
br = mpc.branch;
f = br(:, 1);  t = br(:, 2);
res.Sf = V(f) .* conj(Yf * V) * base;
res.St = V(t) .* conj(Yt * V) * base;
res.lossMW = sum(real(res.Sf + res.St));
rate = br(:, 6);  rate(rate <= 0) = Inf;
res.loading = max(abs(res.Sf), abs(res.St)) ./ rate;
end

function v = getfield_default(s, name, def)
if isfield(s, name) && ~isempty(s.(name)), v = s.(name); else, v = def; end
end
