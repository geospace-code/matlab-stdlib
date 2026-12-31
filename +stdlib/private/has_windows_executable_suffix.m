function i = has_windows_executable_suffix(file)

pec = getenv('PATHEXT');
if isempty(pec)
  pec = '.COM;.EXE;.BAT;.CMD';
end
pe = split(string(pec), pathsep);
pe(pe == "") = [];

i = any(strcmpi(stdlib.suffix(file), pe));

end
