%% IS_EXE is file executable
% does not check if the file is actually a binary executable
% On Windows, readability is used as an approximation of execute permission.
% On Unix, checks only the UserExecute property, not GroupExecute or OtherExecute.
% This approximation may differ from the operating system's access check,
% including when group permissions, ACLs, or mount options affect access.
% A true result does not guarantee that the operating system can run the file.
%
%%% inputs
% * file: path to check
% * backend: native or legacy
%%% Outputs
% * y: true if the file passes the platform-specific check described above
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
      y = a.UserExecute;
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
        y = a.UserExecute;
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
