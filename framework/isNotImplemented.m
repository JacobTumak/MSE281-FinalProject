function tf = isNotImplemented(err)
%ISNOTIMPLEMENTED  True if an error came from a math/ stub (see notImplemented).
tf = strcmp(err.identifier, 'OSCAR:notImplemented');
end
