function y = is_exe(file)
arguments
  file string
end

if isunix
  props = "UserExecute";
else
  props = "Readable";
end

y = getPermissions(filePermissions(file), props);

end
