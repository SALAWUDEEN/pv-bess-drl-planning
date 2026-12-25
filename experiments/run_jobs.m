function run_jobs(J, nWorkers)
%RUN_JOBS  Run a list of ONE_JOB jobs in parallel. Finished jobs are on disk and are
%   skipped, so an interrupted study continues where it stopped.
J = J(~cellfun(@(j) isfile(j.file), J));  fprintf('%d jobs\n', numel(J));
if isempty(J), return; end
if isempty(gcp('nocreate'))
    cl = parcluster('Processes');  cl.NumWorkers = nWorkers;  parpool(cl, nWorkers);
end
t0 = tic;  f = parallel.FevalFuture.empty;  bad = 0;
for k = 1:numel(J), f(k) = parfeval(@one_job, 0, J{k}); end        % one job at a time per worker
for k = 1:numel(J)
    try
        i = fetchNext(f);  [~, a] = fileparts(J{i}.file);
        fprintf('%5.1f min  %s %s\n', toc(t0) / 60, J{i}.net, a);
    catch e
        bad = bad + 1;  fprintf('FAILED: %s\n', getReport(e));
    end
end
assert(bad == 0, '%d jobs failed, see the messages above.', bad);
end
