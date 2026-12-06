function d = loadLabData(file)
%LOADLABDATA  Read one lab CSV file, convert to SI units and keep its provenance.
%
%   d = loadLabData('data/lab1_D1.csv')
%
%   File format (see data/README.md):
%     # comment lines first: OSCAR ID, configuration, who/when, etc.
%     header row:   name [unit], name [unit], ...
%     numeric rows: comma-separated
%
%   Time-series files need a time column (t / time) and a displacement
%   column (x / disp / position); acceleration (a / acc) and command
%   (u / pwm) are optional.
%   Frequency-sweep files need a frequency column (f [Hz] or w [rad/s]) and
%   an amplitude column (X / amp); command amplitude (U / pwm), phase
%   (phase / phi [deg]) or time delay (dt / delay [s]) are optional.
%
%   Output d: .kind ('time' or 'sweep'), .source, .meta (comment lines),
%   .header, .importedAt, and the SI columns (.t .x .a .u or .w .f .X .U
%   .phaseDeg .ratio .ratioLabel).

fid = fopen(file, 'r');
if fid < 0, error('OSCAR:import', 'Could not open %s', file); end
cleaner = onCleanup(@() fclose(fid));

meta = {};
line = fgetl(fid);
while ischar(line) && (isempty(strtrim(line)) || strncmp(strtrim(line), '#', 1))
    if ~isempty(strtrim(line)), meta{end+1} = strtrim(regexprep(line, '^\s*#\s*', '')); end %#ok<AGROW>
    line = fgetl(fid);
end
if ~ischar(line), error('OSCAR:import', '%s has no header row.', file); end
header = strtrim(strsplit(line, ','));

rows = [];
line = fgetl(fid);
while ischar(line)
    if ~isempty(strtrim(line)) && ~strncmp(strtrim(line), '#', 1)
        vals = str2double(strsplit(line, ','));
        if numel(vals) == numel(header), rows(end+1, :) = vals; end %#ok<AGROW>
    end
    line = fgetl(fid);
end
if isempty(rows), error('OSCAR:import', '%s has no numeric rows.', file); end

[names, units] = deal(cell(size(header)));
for k = 1:numel(header)
    tok = regexp(header{k}, '^\s*([^\[\(]*?)\s*[\[\(]\s*([^\]\)]*)\s*[\]\)]', 'tokens', 'once');
    if isempty(tok)
        names{k} = lower(strtrim(header{k})); units{k} = '';
    else
        names{k} = lower(strtrim(tok{1})); units{k} = strtrim(tok{2});
    end
end

[~, fname, ext] = fileparts(file);
d = struct('source', [fname ext], 'path', file, 'meta', {meta}, ...
    'header', {header}, 'importedAt', datestr(now, 'yyyy-mm-dd HH:MM'));

col = @(aliases) findCol(names, aliases);
iF = col({'f', 'freq', 'frequency', 'w', 'omega'});
if ~isempty(iF)
    % ----- frequency sweep ---------------------------------------------
    d.kind = 'sweep';
    v = rows(:, iF);
    if any(strcmp(names{iF}, {'w', 'omega'})) || strcmpi(units{iF}, 'rad/s')
        d.w = v; d.f = v / (2*pi);
    else
        d.f = v * unitScale(units{iF}, 'Hz'); d.w = 2*pi*d.f;
    end
    iX = col({'x', 'amp', 'amplitude', 'xamp'});
    if isempty(iX), error('OSCAR:import', 'Sweep file needs an amplitude column (X [mm]).'); end
    d.X = rows(:, iX) * unitScale(units{iX}, 'm');
    iU = col({'u', 'pwm', 'command'});
    if ~isempty(iU)
        d.U = rows(:, iU);
        d.ratio = d.X ./ d.U;
        d.ratioLabel = sprintf('X/U [m per %s]', defaultStr(units{iU}, 'PWM count'));
    else
        d.U = [];
        d.ratio = d.X;
        d.ratioLabel = 'X [m] (no command column)';
    end
    iP = col({'phase', 'phi'});
    iD = col({'dt', 'delay', 'lag'});
    if ~isempty(iP)
        d.phaseDeg = rows(:, iP);
        if strcmpi(units{iP}, 'rad'), d.phaseDeg = d.phaseDeg * 180/pi; end
    elseif ~isempty(iD)
        % positive delay = output lags input -> negative phase
        d.phaseDeg = -360 * d.f .* rows(:, iD) * unitScale(units{iD}, 's');
    else
        d.phaseDeg = NaN(size(d.f));
    end
else
    % ----- time series ----------------------------------------------------
    d.kind = 'time';
    iT = col({'t', 'time'});
    iX = col({'x', 'disp', 'displacement', 'position', 'pos'});
    if isempty(iT) || isempty(iX)
        error('OSCAR:import', ['Time-series file needs "t [s]" and "x [mm]" columns. ' ...
            'Header found: %s'], strjoin(header, ', '));
    end
    d.t = rows(:, iT) * unitScale(units{iT}, 's');
    d.x = rows(:, iX) * unitScale(units{iX}, 'm');
    iA = col({'a', 'acc', 'accel', 'acceleration'});
    if ~isempty(iA), d.a = rows(:, iA) * unitScale(units{iA}, 'm/s^2'); else, d.a = []; end
    iU = col({'u', 'pwm', 'command'});
    if ~isempty(iU), d.u = rows(:, iU); else, d.u = []; end
end
end

function k = findCol(names, aliases)
k = [];
for a = 1:numel(aliases)
    hit = find(strcmp(names, aliases{a}), 1);
    if ~isempty(hit), k = hit; return; end
end
end

function s = defaultStr(s, def)
if isempty(s), s = def; end
end

function scale = unitScale(unit, siUnit)
%UNITSCALE  Factor that converts a value in "unit" to SI. Blank = already SI.
u = lower(strrep(strtrim(unit), ' ', ''));
switch u
    case {'', 'm', 's', 'hz', 'm/s^2', 'm/s2'}, scale = 1;
    case 'mm',            scale = 1e-3;
    case 'cm',            scale = 1e-2;
    case 'ms',            scale = 1e-3;
    case 'g',             scale = 9.80665;
    case {'mm/s^2', 'mm/s2'}, scale = 1e-3;
    otherwise
        warning('OSCAR:import', 'Unknown unit "%s"; assuming %s.', unit, siUnit);
        scale = 1;
end
end
