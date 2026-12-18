function backend = filterBackend(backend, funcName)
arguments
  backend (1,:) string
  funcName {mustBeTextScalar} = ''
end
%FILTERBACKENDS Filter backends
%   backend = filterBackends(backend) filters the input backend list to remove
%   backends that are not supported. If the input
%   backend list is empty, the output will also be empty.

if isempty(backend)
  backend = functionBackends(funcName);
end

if any(contains(backend, "native"))
  switch funcName
    case {'create_symlink', 'is_symlink', 'read_symlink'}
      no = isMATLABReleaseOlderThan('R2024b');
    otherwise
      no = false;
  end

  if no
    backend = backend(backend ~= "native");
  end
end

if any(contains(backend, "python"))

  no = ~stdlib.has_python();
  if ~no
    switch funcName
      case {'cpu_load', 'get_owner', 'get_process_priority', 'get_uid'}
        no = ispc();
      case 'is_admin'
        if ispc()
          no = isMATLABReleaseOlderThan('R2024a');
        end
      case 'is_dev_drive'
        pyv = stdlib.python.version();
        no = any(pyv(1:2) < [3, 12]);
      case 'zstandard_extract'
        pyv = stdlib.python.version();
        no = pyv(1) < 3 || (pyv(1) == 3 && pyv(2) < 14);
        if ~no
          try
            py.importlib.import_module('compression.zstd');
          catch e
            if strcmp(e.identifier, 'MATLAB:Python:PyException') && ...
                contains(e.message, ["ImportError", "ModuleNotFoundError"])
              no = true;
            else
              rethrow(e)
            end
          end
        end
    end
  end

  if no
    backend = backend(backend ~= "python");
  end

end


if any(contains(backend, "dotnet"))
  no = ~stdlib.has_dotnet();
  if ~no
    switch funcName
      case {'create_symlink', 'read_symlink'}
        no = stdlib.dotnet.api() < 6;
      case {'get_owner'}
        no = ~ispc() || stdlib.dotnet.api() < 5;
      case {'get_uid', 'is_admin'}
        no = ~ispc();
      case {'ram_total', 'uptime'}
        no = stdlib.dotnet.api() < 5;
      case {'zstandard_extract'}
        no = stdlib.dotnet.api() < 11;
    end
  end

  if no
    backend = backend(backend ~= "dotnet");
  end
end


if any(contains(backend, "java"))
  no = ~stdlib.has_java();

  if ~no
    switch funcName
      case {'device', 'hard_link_count', 'inode', 'is_admin'}
        no = ispc();
    end
  end

  if no
    backend = backend(backend ~= "java");
  end
end


if(any(contains(backend, "shell")))
  switch funcName
    case 'is_dev_drive'
      no = ispc() && ~stdlib.is_admin();
    case 'get_max_open_files'
      no = ispc();
    case 'zstandard_extract'
      no = isempty(stdlib.which('zstd'));
    otherwise
      no = false;
  end

  if no
    backend = backend(backend ~= "shell");
  end
end

end
