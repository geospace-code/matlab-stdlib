%% PYTHON.IS_EXE
%
% https://docs.python.org/3/library/os.html#os.access

function y = is_exe(file)

y = isfile(file) && logical(py.os.access(file, py.os.X_OK));

end
