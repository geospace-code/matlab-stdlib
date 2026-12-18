%% INSTALL_DOTNET install the .NET Runtime
% this can be used with dotnetenv() etc.
% https://www.mathworks.com/help/matlab/ref/dotnetenv.html

function installDir = installDotNet(installDir)
arguments
  installDir (1,1) string = ""
end

root = fileparts(fileparts(mfilename('fullpath')));
addpath(root)

if ispc()
  cmd = "winget install --id=Microsoft.DotNet.DesktopRuntime.11 --exact --architecture x64";
else

if ~strlength(installDir)
  installDir = default_installdir();
end
if ~isfolder(installDir)
  mkdir(installDir);
end

url = 'https://dot.net/v1/dotnet-install.sh';

scr = websave(fullfile(installDir, 'dotnet-install.sh'), url);

cmd = sprintf('sh -c "%s --install-dir %s"', scr, installDir);

setPermissions(filePermissions(scr), "UserExecute", true);

end

disp(cmd)

s = system(cmd);
ok = 0;
if ispc()
  ok(end+1) = -1978335189;
end
if ~stdlib.is_matlab_online()
  assert(ismember(s, ok))
end

if isunix()
  setenv('DOTNET_ROOT', installDir)

  disp("add to " + fullfile(userpath, 'startup.m') + " the line:")
  disp("setenv('DOTNET_ROOT','" + installDir + "')")

  [~, m] = system(sprintf('%s/dotnet --info', installDir));
  disp(m)
end

assert(NET.isNETSupported)

dotnetenv()

end


function d = default_installdir()

if ispc()
  h = getenv('USERPROFILE');
else
  h = getenv('HOME');
end
d = fullfile(h, '.dotnet');

end
