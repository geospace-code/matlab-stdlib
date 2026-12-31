function y = is_writable(file)
arguments
  file (1,1) string
end

y = getPermissions(filePermissions(file), "Writable");

end
