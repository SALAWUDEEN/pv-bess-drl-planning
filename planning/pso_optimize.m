function out = pso_optimize(fobj, lb, ub, opt, seed)
%PSO_OPTIMIZE  Particle swarm optimisation:
%   v(k+1) = w v(k) + c1 r1 (p_best - x(k)) + c2 r2 (g_best - x(k)),  x(k+1) = x(k) + v(k+1)
%   inertia w decreasing linearly wMax -> wMin; velocity clamped; the first
%   dimension (bus index) is rounded to the nearest candidate after every update.
%   opt fields: nParticles, nIter, wMax, wMin, c1, c2, vmaxFrac
rs = RandStream('mt19937ar', 'Seed', seed);
D = numel(lb);  N = opt.nParticles;  It = opt.nIter;
lb = lb(:)';  ub = ub(:)';
Vmax = opt.vmaxFrac * (ub - lb);
X = lb + rand(rs, N, D) .* (ub - lb);
X(:, 1) = randi(rs, [lb(1) ub(1)], N, 1);
V = (2 * rand(rs, N, D) - 1) .* Vmax * 0.5;
F = zeros(N, 1);
for i = 1:N, F(i) = fobj(X(i, :)); end
pb = X;  pf = F;
[gf, ig] = min(F);  g = X(ig, :);
hist = zeros(It + 1, 1);  hist(1) = gf;
meanHist = zeros(It + 1, 1);  meanHist(1) = mean(F);
nEval = N;
tStart = tic;
for k = 1:It
    w = opt.wMax - (opt.wMax - opt.wMin) * (k - 1) / max(It - 1, 1);
    r1 = rand(rs, N, D);  r2 = rand(rs, N, D);
    V = w * V + opt.c1 * r1 .* (pb - X) + opt.c2 * r2 .* (g - X);
    V = max(min(V, Vmax), -Vmax);
    X = X + V;
    outside = X < lb | X > ub;
    X = min(max(X, lb), ub);
    V(outside) = 0;
    X(:, 1) = round(X(:, 1));
    for i = 1:N
        F(i) = fobj(X(i, :));
        if F(i) < pf(i), pf(i) = F(i); pb(i, :) = X(i, :); end
    end
    nEval = nEval + N;
    [m, im] = min(pf);
    if m < gf, gf = m; g = pb(im, :); end
    hist(k + 1) = gf;
    meanHist(k + 1) = mean(F);
end
out.x = g;  out.f = gf;  out.hist = hist;  out.meanHist = meanHist;
out.nEval = nEval;  out.time = toc(tStart);
end
