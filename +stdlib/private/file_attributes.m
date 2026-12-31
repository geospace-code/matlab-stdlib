function r = file_attributes(file)
arguments
  file {mustBeTextScalar}
end

[s, r] = fileattrib(file);

if ~s
  error('stdlib:file_attributes', 'Error executing fileattrib(%s): %s', file, r);
end

end
