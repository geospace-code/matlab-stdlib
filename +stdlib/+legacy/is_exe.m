%% LEGACY.IS_EXE

function y = is_exe(file)

[s, a] = fileattrib(file);

if s ~= 1
  y = false;
elseif ispc()
  y = a.UserRead;
else
  y = a.UserExecute;
end

end
