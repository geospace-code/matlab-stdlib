%% DOTNET.ZSTANDARD_EXTRACT decompress a .zst file using .NET >= 11

function out_file = zstandard_extract(archive, out_dir)

persistent compressionLoaded
if isempty(compressionLoaded)
  NET.addAssembly('System.IO.Compression');
  compressionLoaded = true;
end

[~, name] = fileparts(archive);
out_file = fullfile(out_dir, name);
temporary = tempname(out_dir);
cleanup = onCleanup(@() removePartial(temporary));
decompress(archive, temporary);
System.IO.File.Move(temporary, out_file);
end

function decompress(archive, temporary)
input = System.IO.File.OpenRead(archive);
inputCleanup = onCleanup(@() input.Dispose());

decoder = System.IO.Compression.ZstandardStream(input, ...
  System.IO.Compression.CompressionMode.Decompress, true);
decoderCleanup = onCleanup(@() decoder.Dispose());

output = System.IO.File.Open(temporary, System.IO.FileMode.CreateNew);
outputCleanup = onCleanup(@() output.Dispose());

decoder.CopyTo(output);

clear('outputCleanup', 'decoderCleanup', 'inputCleanup')
end

function removePartial(file)
if isfile(file)
  delete(file)
end
end
