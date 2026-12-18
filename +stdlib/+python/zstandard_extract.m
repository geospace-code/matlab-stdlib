%% PYTHON.ZSTANDARD_EXTRACT decompress a .zst file using Python >= 3.14

function out_file = zstandard_extract(archive, out_dir)

zstd = py.importlib.import_module('compression.zstd');
shutil = py.importlib.import_module('shutil');

[~, name] = fileparts(archive);
out_file = fullfile(out_dir, name);

input = zstd.open(char(archive), 'rb');
inputCleanup = onCleanup(@() input.close());
output = py.builtins.open(char(out_file), 'xb');

try
  copyToFile(shutil, input, output);
catch e
  delete(out_file)
  rethrow(e)
end
end

function copyToFile(shutil, input, output)
outputCleanup = onCleanup(@() output.close());
shutil.copyfileobj(input, output);
output.close();
end
