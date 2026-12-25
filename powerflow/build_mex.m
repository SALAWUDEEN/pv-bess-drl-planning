function build_mex
%BUILD_MEX  Compile the power-flow core (needs MATLAB Coder and a C compiler).
%   Without the MEX file the MATLAB solver is used and gives the same results.
c = coder.typeof(1i, [80 1], [1 0]);  r = coder.typeof(0, [80 1], [1 0]);
cfg = coder.config('mex');  cfg.IntegrityChecks = false;  cfg.ResponsivenessChecks = false;
d = fullfile(fileparts(mfilename('fullpath')));  old = cd(d);  k = onCleanup(@() cd(old));
codegen('pf_core', '-config', cfg, '-args', {coder.typeof(1i, [80 80], [1 1]), c, c, r, c, r, r, r, ...
    coder.typeof(0, [40 5], [1 0]), 0, 0, 0, false}, '-o', 'pf_core_mex', '-d', fullfile(tempdir, 'pf_core_cg'));
end
