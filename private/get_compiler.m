function [comp, shell] = get_compiler(lang)
arguments
  lang (1,1) string {mustBeMember(lang, ["c", "c++", "fortran"])}
end

shell = string.empty;

lang = lower(lang);

co = mex.getCompilerConfigurations(lang);

if isempty(co)
  switch lang
    case 'fortran'
      comp = getenv('FC');
    case 'c++'
      comp = getenv('CXX');
    case 'c'
      comp = getenv('CC');
    otherwise
      error('Unknown language: %s', lang)
  end
else
  comp = co.Details.CompilerExecutable;
  % disp(lang + " compiler: " + co.ShortName + " " + co.Name + " " + co.Version + " " + comp)
end
if stdlib.strempty(comp)
  return
end

if ispc()
  if isempty(co)
    if contains(comp, ["gcc", "g++", "gfortran"])
      shell = "set PATH=" + fileparts(comp) + pathsep + "%PATH%";
    end
  else
    if startsWith(co.ShortName, "INTEL" | "MSVC")
      shell = join([stdlib.append('"',string(co.Details.CommandLineShell),'"'), ...
                  co.Details.CommandLineShellArg], " ");
    elseif startsWith(co.ShortName, "mingw64")
      shell = "set PATH=" + fileparts(comp) + pathsep + "%PATH%";
    end
  end
end

end
