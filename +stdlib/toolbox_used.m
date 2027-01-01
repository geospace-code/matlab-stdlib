%% TOOLBOX_USED list all Matlab toolboxes used by all functions in pkgPath
%
%%% inputs
% * pkgPath: path to user namespace or file. Example: 'stdlib' or 'stdlib.cpu_arch'
%%% Outputs
% * tbxMathworks: Mathworks toolbox names used
% * funUser: all user function files under pkgPath

function [tbxMathworks, funUser] = toolbox_used(name)
arguments
  name {mustBeTextScalar}
end

n = name;

if ~isMATLABReleaseOlderThan('R2026a')
  f = namespaceFunctions(name);
  if ~isempty(f)
    n = f(1).NamespaceName + "." + string({f.Name});
  end
end

try
  [user, mathworks] = matlab.codetools.requiredFilesAndProducts(n);
catch e
  rethrow(e)
end

tbxMathworks = string({mathworks.Name}).';

funUser = string(user).';

end
