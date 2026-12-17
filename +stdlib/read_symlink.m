%% READ_SYMLINK get next link of a symbolic link chain
%
% error or empty string if path is not a symlink.
% If symbolic link chain, returns next link in chain.
%
% To fully resolve a symlink chain use stdlib.canonical()
%
%%% inputs
% * file: path to symbolic link
% * backend: backend to use
%%% Outputs
% * i: target of symbolic link
% * b: backend used

function [i, b] = read_symlink(file, backend)
arguments
  file {mustBeTextScalar,mustBeSymbolicLink}
  backend (1,:) string = string.empty
end

[i, b] = getUsingBackend(backend, mfilename, file);

end
