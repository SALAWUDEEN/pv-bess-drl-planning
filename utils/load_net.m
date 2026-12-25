function [prof, sys, rep, p] = load_net(net)
p = planning_params(net);  prof = build_profiles(p);
sys = build_system(feval(net), p);
rep = cluster_rep_days(prof, sys, p.rep.K, p);
if ~isfolder(p.out.dir), mkdir(p.out.dir); end
end
