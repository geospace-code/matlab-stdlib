%% ZSTANDARD_EXTRACT decompress a Zstandard archive file into an existing directory
%
% The output filename is the archive basename with the .zst suffix removed.
% A .tar.zst file produces a .tar file; tar contents are not unpacked.
% Existing output files are not overwritten. I/O and decompression errors
% are thrown, and partial output is removed.
%
% Outputs: file is the output file, or missing if no backend is available;
% b is the backend used.

function [file, b] = zstandard_extract(archive, out_dir, backend)
arguments
  archive (1,1) string {mustBeFile}
  out_dir (1,1) string {mustBeFolder}
  backend (1,:) string = string.empty
end

[file, b] = getUsingBackend(backend, mfilename, archive, out_dir);

end
