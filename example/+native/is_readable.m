function y = is_readable(file)
arguments
  file (1,1) string
end

y = getPermissions(filePermissions(file), "Readable");

end
