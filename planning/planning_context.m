function ctx = planning_context(sys, prof, rep, cand, p, degAware, weights)
%PLANNING_CONTEXT  Data shared by every evaluation of the planning objective:
%   representative days, candidate buses, weights and the no-PV-BESS baseline
%   used to normalise each objective term.
if nargin < 6 || isempty(degAware), degAware = p.bess.degAware; end
if nargin < 7 || isempty(weights), weights = p.pso.weights; end
ctx.sys = set_pv_penetration(sys, p.scen.planningPV);
ctx.p = p;
ctx.p.bess.degAware = degAware;
ctx.degAware = degAware;
ctx.w = weights(:)';
ctx.cand = cand(:);
ctx.rep = rep;
ctx.days = cell(numel(rep.days), 1);
for k = 1:numel(rep.days)
    ctx.days{k} = get_day(prof, rep.days(k), p);
    if isfield(p.scen, 'loadScale'), ctx.days{k}.growth = p.scen.loadScale; end
    if isfield(p.scen, 'tariffScale'), ctx.days{k}.tariff = ctx.days{k}.tariff * p.scen.tariffScale; end
end
ctx.peakIdx = find(rep.days == rep.peakDay, 1);
ctx.peakHour = rep.peakHour;
ctx.Cref = 150e6 * crf(p.econ.r, p.econ.Y);        % fixed, so the cost weight does not move with the budget
none = struct('bus', cand(1), 'Ppv', 0, 'Pbess', 0, 'Ebess', 0);
ctx.base = planning_eval(none, ctx);
lb = p.pso.lb;  ub = p.pso.ub;
ub(1) = numel(cand);
ctx.lb = lb;  ctx.ub = ub;
end
