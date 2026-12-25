function [F, det] = design_cost(z, ctx)
%DESIGN_COST  Objective of z = [site, PV MW, BESS MW, duration h] (all methods).
[F, det] = planning_objective([z(1:3), z(3) * z(4)], ctx);
end
