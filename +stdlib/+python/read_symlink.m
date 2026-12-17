%% PYTHON.READ_SYMLINK get next link of a symbolic link chain
%
% error if path is not a symlink
% if symlink chain, returns next link in chain.

function r = read_symlink(file)

p = py.pathlib.Path(file);

% https://docs.python.org/3/library/pathlib.html#pathlib.Path.readlink

r = string(py.str(p.readlink()));
if ispc() && startsWith(r, '\\?\')
  r = extractAfter(r, '\\?\');
end

end
