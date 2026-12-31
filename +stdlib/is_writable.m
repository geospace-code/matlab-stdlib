%% IS_WRITABLE is path writable by the current user
%
% This approximation may differ from the operating system's access check,
% including when group permissions, ACLs, or mount options affect access.
%
%%% Inputs
% * p: path to file or folder
% * backend: native or legacy
%%% Outputs
% * y: true if file is writable

function [y, backend] = is_writable(p, backend)
arguments
  p string {mustBeFileOrFolder}
  backend (1,1) string = nativeOrLegacyPerms()
end

switch backend
  case 'legacy'
    [s, a] = fileattrib(p);
    y = s == 1 && a.UserWrite;
  case 'native'
    a = filePermissions(p);
    y = reshape([a.Writable], size(p));
  otherwise
    error('Unknown backend %s', backend)
end

end
