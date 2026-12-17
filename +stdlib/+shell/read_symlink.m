%% SHELL.READ_SYMLINK get next link of a symbolic link chain
%
% empty if path is not a symlink
% error if path doesn't exist at all (i.e. not even a symlink)
%
% https://www.man7.org/linux/man-pages/man1/readlink.1.html
% https://ss64.com/mac/stat.html
% https://ss64.com/ps/get-item.html

function [r, cmd] = read_symlink(file)

if isunix()
  cmd = sprintf('readlink -n "%s"', file);
else
  cmd = sprintf('pwsh -c "(Get-Item -Path ''%s'').Target"', file);

  % cmd = sprintf('fsutil reparsepoint query "%s"', file);
  % worried if searching for "Tag value: Symbolic Link" might be locale dependent
end

[s, m] = system(cmd);
assert(s == 0, 'stdlib:shell:read_symlink', 'Error executing read_symlink(%s) command %s: %s', file, cmd, m);

r = string(deblank(m));

end
