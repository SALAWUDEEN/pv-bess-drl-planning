classdef EvalLog < handle
%EVALLOG  Counts objective evaluations and records the best-so-far trace.
    properties, ctx; trace = []; best = Inf; z = []; end
    methods
        function o = EvalLog(ctx), o.ctx = ctx; end
        function F = f(o, z)
            z = z(:)';  F = design_cost(z, o.ctx);
            if F < o.best, o.best = F;  o.z = z; end
            o.trace(end + 1) = o.best;
        end
    end
end
