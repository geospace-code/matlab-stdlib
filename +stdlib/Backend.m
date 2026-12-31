%% BACKEND auto-selection of function backend per-function
% the user can specify a backend, or else this class automatically
% determines suitable backends for the system.
%
% * 'shell' is usually the slowest, but most compatible.
% * 'python' or 'dotnet' are among the fastest, but not always available
% * 'java' may be available and medium speed
% * 'native' uses the latest Matlab syntax available
% * 'legacy' is Matlab syntax for older Matlab versions. Sometimes legacy is faster than native, but native is more robust/general.

classdef Backend < matlab.mixin.SetGet

properties (Constant)
optionalBackends = ["java", "python", "dotnet"]
namespace = "stdlib"
end

properties
backends string = ["native", "legacy", "shell"]
func
backend
end

methods

function self = Backend(functionName, backendReq)
arguments
  functionName (1,1) string = ""
  backendReq (1,:) string = string.empty
end

if isempty(backendReq) || ~isscalar(backendReq)
  for i = 1:numel(self.optionalBackends)
    f = str2func(sprintf('%s.has_%s', self.namespace, self.optionalBackends(i)));
    if f()
      self.backends = [self.optionalBackends(i), self.backends];
    end
  end
end

if strlength(functionName)
  self.func = self.getFunc(functionName, backendReq);
end

end


function backendAvailable = select(self, functionName, backendReq, firstOnly)
arguments
  self
  functionName (1,1) string
  backendReq (1,:) string = string.empty
  firstOnly (1,1) logical = false
end

backendAvailable = string.empty;

if ~any(strlength(backendReq))
  backendReq = self.backends;
end

for m = backendReq
  switch m
    case 'dotnet'
      if ~ismember('dotnet', self.backends) || isempty(filterBackend("dotnet", functionName))
        continue
      end

    case 'java'
      if ~ismember('java', self.backends) || isempty(filterBackend("java", functionName))
        continue
      end

    case 'python'
      if ~ismember('python', self.backends) || isempty(filterBackend("python", functionName))
        continue
      end

    case 'native'
      if isempty(filterBackend('native', functionName))
        continue
      end

    case 'legacy'
      if isempty(filterBackend('legacy', functionName))
        continue
      end

    case 'shell'
      if isempty(filterBackend('shell', functionName))
        continue
      end
  end

  if ~isempty(which(sprintf('%s.%s.%s', self.namespace, m, functionName)))
    backendAvailable(end+1) = m; %#ok<AGROW>
    if firstOnly
      return
    end
  end

end

end


function func = getFunc(self, functionName, backendReq)
arguments
  self
  functionName (1,1) string
  backendReq (1,:) string = string.empty
end

if isscalar(backendReq)
  self.backend = backendReq;
else
  self.backend = self.select(functionName, backendReq, true);
end

if isempty(self.backend)
  func = missing;
else
  func = str2func(sprintf('%s.%s.%s', self.namespace, self.backend, functionName));
end

end

end
end
