%% DOTNET.READ_SYMLINK get next link of a symbolic link chain
% .NET >= 6 required
%
% error if path is not a symlink
% if symlink chain, returns next link in chain.
%
% https://learn.microsoft.com/en-us/dotnet/api/system.io.filesysteminfo.resolvelinktarget

function r = read_symlink(file)

h = System.IO.FileInfo(file);
r = string(h.LinkTarget);
% on Unix, this can be empty if the file is not a symlink

end
