%% IS_READABLE is file readable by the current user
%
% This approximation may differ from the operating system's access check,
% including when group permissions, ACLs, or mount options affect access.
%
%%% Inputs
% * p: single path string
% * backend: native or legacy
%%% Outputs
% * y: true if file is readable

function [y, backend] = is_readable(p, backend)
arguments
  p string {mustBeFileOrFolder}
  backend (1,1) string = nativeOrLegacyPerms()
end

switch backend
  case 'legacy'
    [s, a] = fileattrib(p);
    y = s == 1 && a.UserRead;
  case 'native'
    a = filePermissions(p);
    y = reshape([a.Readable], size(p));
  otherwise
    error('Unknown backend %s', backend)
end

end
