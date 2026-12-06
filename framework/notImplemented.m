function notImplemented(name)
%NOTIMPLEMENTED  Raise the standard "this math function is still a stub" error.
%   Every empty function in math/ calls this. The GUI, runChecks and the CI
%   tests all recognize the error ID 'OSCAR:notImplemented' and show
%   "not implemented yet" instead of treating it as a crash.
error('OSCAR:notImplemented', ...
    '%s is not implemented yet. Open math/%s.m and fill it in.', name, name);
end
