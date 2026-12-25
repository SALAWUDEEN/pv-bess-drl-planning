function [Pd, Qd] = hour_loads(sys, loadpuRow, pvpu, growth)
%HOUR_LOADS  Bus active/reactive demand for one hour (MW, MVAr).
%   loadpuRow : 1 x nClass per-unit load of each load class this hour
%   pvpu      : per-unit PV output this hour (background PV is netted off the load)
%   growth    : load growth multiplier (default 1)
if nargin < 4 || isempty(growth), growth = 1; end
L = ones(sys.nb, 1);
k = sys.cls > 0;
L(k) = loadpuRow(sys.cls(k));
Pd = sys.PdPeak .* L * growth - sys.pvBaseMWp * pvpu;
Qd = sys.QdPeak .* L * growth;
end
