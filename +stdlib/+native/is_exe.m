%% NATIVE.IS_EXE

function y = is_exe(file)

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
else
  y = false;
end

end
