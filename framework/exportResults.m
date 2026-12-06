function exportResults(res, file)
%EXPORTRESULTS  Save a simulation result to CSV with its parameters as provenance.
%   exportResults(res, 'results/run1.csv')   (res comes from runTwin)
fid = fopen(file, 'w');
if fid < 0, error('OSCAR:export', 'Could not write %s', file); end
cleaner = onCleanup(@() fclose(fid));

fprintf(fid, '# OSCAR digital twin simulation, exported %s\n', datestr(now, 'yyyy-mm-dd HH:MM'));
fprintf(fid, '# target = %s, input = %s, amp = %g (SI), freq = %g Hz, tStep = %g s, x0 = %g m, v0 = %g m/s\n', ...
    res.target, res.in.type, res.in.amp, res.in.freqHz, res.in.tStep, res.in.x0, res.in.v0);
pf = fieldnames(res.p);
for k = 1:numel(pf)
    v = res.p.(pf{k});
    if isnumeric(v) || islogical(v)
        fprintf(fid, '# p.%s = %g\n', pf{k}, v);
    end
end
for k = 1:size(res.stages, 1)
    fprintf(fid, '# stage %s: %s %s\n', res.stages{k, :});
end

names = fieldnames(res.sig);
units = struct('input', 'SI', 'F', 'N', 'u', '-', 'theta', 'rad', 'omega', 'rad/s', ...
    'ym', 'm', 'x', 'm', 'v', 'm/s', 'aTrue', 'm/s^2', 'aSensor', 'm/s^2', ...
    'aFilt', 'm/s^2', 'vin', '-', 'vf', '-');
cols = res.t;
hdr = {'t [s]'};
for k = 1:numel(names)
    s = res.sig.(names{k});
    if numel(s) == numel(res.t)
        u = 'SI';
        if isfield(units, names{k}), u = units.(names{k}); end
        hdr{end+1} = sprintf('%s [%s]', names{k}, u); %#ok<AGROW>
        cols(:, end+1) = s(:); %#ok<AGROW>
    end
end
fprintf(fid, '%s\n', strjoin(hdr, ', '));
fmt = [repmat('%.6g, ', 1, size(cols, 2) - 1) '%.6g\n'];
fprintf(fid, fmt, cols.');
end
