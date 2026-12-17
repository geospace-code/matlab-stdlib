%% JAVA.READ_SYMLINK get next link of a symbolic link chain
%
% error if path is not a symlink
% if symlink chain, returns next link in chain.
%
% https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/nio/file/Files.html#readSymbolicLink(java.nio.file.Path)


function r = read_symlink(file)

% must be absolute path
% must not be .canonical or symlink is gobbled!

r = string(java.nio.file.Files.readSymbolicLink(javaAbsolutePath(file)));

end
