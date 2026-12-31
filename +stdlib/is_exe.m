%% IS_EXE is file executable
% does not check if the file is actually a binary executable
% On Windows, readability is used as an approximation of execute permission.
% On Unix, checks whether any execute permission bit is set.
%
%%% inputs
% * file: path to check
% * backend: native or legacy
%%% Outputs
% * y: true if path is a file and has executable permissions
% * backend: backend used

function [y, backend] = is_exe(file, backend)
arguments
  file {mustBeFile,mustBeTextScalar}
  backend (1,1) string = nativeOrLegacy()
end

y = false;

switch backend
  case 'legacy'
    a = file_attributes(file);
    if ispc()
      y = a.UserRead;
    else
      y = a.UserExecute || a.GroupExecute || a.OtherExecute;
    end
  case 'native'
    a = filePermissions(file);
    while a.Type == matlab.io.FileSystemEntryType.SymbolicLink
      [~, target] = isSymbolicLink(a.AbsolutePath);
      a = filePermissions(target);
    end
    if a.Type == matlab.io.FileSystemEntryType.File
      if ispc()
        y = a.Readable;
      else
        y = a.UserExecute || a.GroupExecute || a.OtherExecute;
      end
    end
  otherwise
    error('Unknown backend %s', backend)
end

end


function b = nativeOrLegacy()

if isMATLABReleaseOlderThan('R2025a')
  b = 'legacy';
else
  b = 'native';
end

end
