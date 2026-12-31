%% SHELL.IS_EXE

function [y, cmd] = is_exe(file)

cmd = '';

if ~isfile(file)
  y = false;
elseif ispc()
  y = missing;
else
  cmd = sprintf('test -x "%s"', file);
  s = system(cmd);
  y = s == 0;
end

end
