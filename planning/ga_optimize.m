function out = ga_optimize(fobj, lb, ub, opt, seed)
%GA_OPTIMIZE  Real-coded genetic algorithm (crossover 0.8, mutation 0.02 per gene).
%   Tournament selection, blend (BLX-0.5) crossover, Gaussian mutation, elitism.
%   The bus gene is integer: inherited from a parent, mutated to a random candidate.
%   opt fields: pop, nGen, pc, pm, nElite, tour
rs = RandStream('mt19937ar', 'Seed', seed);
D = numel(lb);  N = opt.pop;
lb = lb(:)';  ub = ub(:)';
X = lb + rand(rs, N, D) .* (ub - lb);
X(:, 1) = randi(rs, [lb(1) ub(1)], N, 1);
F = zeros(N, 1);
for i = 1:N, F(i) = fobj(X(i, :)); end
hist = zeros(opt.nGen + 1, 1);  hist(1) = min(F);
nEval = N;
tStart = tic;
for g = 1:opt.nGen
    [Fs, o] = sort(F);
    eliteF = Fs(1:opt.nElite);
    Xn = X(o(1:opt.nElite), :);
    while size(Xn, 1) < N
        pa = tournament(rs, F, opt.tour);  pbi = tournament(rs, F, opt.tour);
        c1 = X(pa, :);  c2 = X(pbi, :);
        if rand(rs) < opt.pc
            al = -0.5 + 2 * rand(rs, 1, D);
            n1 = c1 + al .* (c2 - c1);
            n2 = c2 + al .* (c1 - c2);
            sw = rand(rs) < 0.5;
            n1(1) = sw * c1(1) + ~sw * c2(1);
            n2(1) = sw * c2(1) + ~sw * c1(1);
            c1 = n1;  c2 = n2;
        end
        Xn = [Xn; c1; c2]; %#ok<AGROW>
    end
    Xn = Xn(1:N, :);
    m = rand(rs, N, D) < opt.pm;
    m(1:opt.nElite, :) = false;
    sig = 0.1 * (ub - lb);
    Xn(m) = Xn(m) + reshape(sig(ceil(find(m) / N)), [], 1) .* randn(rs, nnz(m), 1);
    mb = m(:, 1);
    Xn(mb, 1) = randi(rs, [lb(1) ub(1)], nnz(mb), 1);
    Xn = min(max(Xn, lb), ub);
    Xn(:, 1) = round(Xn(:, 1));
    X = Xn;
    for i = opt.nElite + 1:N, F(i) = fobj(X(i, :)); end
    F(1:opt.nElite) = eliteF;                      % elites keep their fitness
    nEval = nEval + N - opt.nElite;
    hist(g + 1) = min(F);
end
[f, i] = min(F);
out.x = X(i, :);  out.f = f;  out.hist = hist;  out.nEval = nEval;  out.time = toc(tStart);
end

function i = tournament(rs, F, k)
c = randi(rs, numel(F), k, 1);
[~, j] = min(F(c));
i = c(j);
end
