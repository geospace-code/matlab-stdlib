%% IS_EXE is file executable
% does not check if the file is actually a binary executable
% On Windows, readability is used as an approximation of execute permission.
% On Unix, uses Python's POSIX access check when enabled, or Java's
% executable-access check when available. Otherwise, checks only the
% UserExecute property. The backends may differ in credential semantics,
% group permissions, ACLs, or mount options.
% A true result does not guarantee that the operating system can run the file.
%
%%% inputs
% * file: path to check
% * backend: python or java (Unix only), native, or legacy
%%% Outputs
% * y: true if the file passes the platform-specific check described above
% * b: backend used
% An unavailable explicit external backend returns missing.

function [y, b] = is_exe(file, backend)
arguments
  file {mustBeFile,mustBeTextScalar}
  backend (1,:) string = string.empty
end

[y, b] = getUsingBackend(backend, mfilename, file);

end
