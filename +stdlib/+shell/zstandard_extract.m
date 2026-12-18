%% SHELL.ZSTANDARD_EXTRACT
%
% * Windows: winget install Meta.Zstandard
% * macOS: brew install zstd
% * Linux: apt install zstd or dnf install zstd

function file = zstandard_extract(archive, out_dir)

[~, name] = fileparts(archive);
file = fullfile(out_dir, name);
assert(~stdlib.exists(file), file + " is existing path")

[ret, msg] = system("zstd -d " + archive + " -o " + file);
assert(ret == 0, "problem extracting %s:  %s", archive, msg)

end
