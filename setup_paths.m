function setup_paths()
%SETUP_PATHS  Put the project folders and MATPOWER on the MATLAB path.
%   MATPOWER supplies the two IEEE cases and the reference power flow. It is looked for
%   on the path first and then in external/matpower8.0 (see README.md).
r = fileparts(mfilename('fullpath'));
addpath(r);
for d = {'config', 'network', 'powerflow', 'data', 'pv', 'battery', 'planning', 'agent', ...
         'agent_variants', 'dispatch', 'economics', 'experiments', 'utils'}
    addpath(fullfile(r, d{1}));
end
if exist('loadcase', 'file') ~= 2
    m = fullfile(r, 'external', 'matpower8.0');
    if ~isfolder(m), error('MATPOWER was not found. Unzip it to external/matpower8.0 (see README.md).'); end
    addpath(fullfile(m, 'lib'), fullfile(m, 'data'), fullfile(m, 'mips', 'lib'), ...
            fullfile(m, 'mp-opt-model', 'lib'), fullfile(m, 'mptest', 'lib'));
end
end
