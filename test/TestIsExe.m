classdef (TestTags = {'pure'}) TestIsExe < WorkingClassDir

properties (TestParameter)
% we don't test plain files like Readme.md b/c some systems like Matlab Online
% have permissions like 777 everywhere
p = {
{'not-exist', false}, ...
{'', false}, ...
{'.', false}, ...
{matlab_path(), true}
}
peb = {{matlab_path(), ispc()}; ...
{'/bin/ls', ~ispc()}; ...
{tempname(), false}
}
backend = {'legacy', 'native'}
external_backend = {'python', 'java'}
path_type = {@char, @string}
end


methods(Test)

function test_is_exe(tc, p)
if isfile(p{1})
  r = stdlib.is_exe(p{1});
  tc.verifyEqual(r, p{2})
else
  if ~strlength(p{1})
    e = 'MATLAB:validators:mustBeNonzeroLengthText';
  else
    e = 'MATLAB:validators:mustBeFile';
  end
  tc.verifyError(@() stdlib.is_exe(p{1}), e)
end
end

function test_is_executable_binary(tc, peb)
b = stdlib.is_executable_binary(peb{1});
tc.verifyEqual(b, peb{2}, peb{1})
end

function test_windows_readable_without_executable_suffix(tc, backend)
tc.assumeTrue(ispc())
if backend == "native"
  tc.assumeFalse(isMATLABReleaseOlderThan('R2025a'))
end

fid = fopen('readable.txt', 'w');
tc.assertGreaterThan(fid, 0)
fclose(fid);
tc.verifyTrue(stdlib.is_exe('readable.txt', 'native'))
end


function test_external_executable(tc, external_backend, path_type)
tc.assumeTrue(external_available(external_backend))
[actual, backend_used] = stdlib.is_exe(path_type(matlab_path()), external_backend);
tc.verifyTrue(actual)
tc.verifyClass(actual, 'logical')
tc.verifyEqual(backend_used, string(external_backend))
end

function test_external_missing_file(tc, external_backend)
tc.verifyError(@() stdlib.is_exe('not-exist', external_backend), ...
  'MATLAB:validators:mustBeFile')
end

end


methods(Test, TestTags={'R2025a'})

function test_external_nonexecutable(tc, external_backend, path_type)
tc.assumeTrue(external_available(external_backend))
tc.assumeFalse(isMATLABReleaseOlderThan('R2025a'))
tc.assumeFalse(ispc(), "no executable permissions on Windows in general")
filename = 'no_execute';
fid = fopen(filename, 'w');
tc.assertGreaterThan(fid, 0)
fclose(fid);

perms = filePermissions(filename);
setPermissions(perms, "UserExecute", false)
setPermissions(perms, "GroupExecute", false)
setPermissions(perms, "OtherExecute", false)

tc.verifyFalse(stdlib.is_exe(path_type(filename), external_backend))
tc.verifyEmpty(stdlib.which(filename))
end

function test_external_symlink(tc, external_backend)
tc.assumeFalse(isMATLABReleaseOlderThan('R2025a'))
tc.assumeTrue(external_available(external_backend))
lname = 'executable-link.exe';
createSymbolicLink(lname, matlab_path())
tc.verifyTrue(stdlib.is_exe(lname, external_backend))
tc.verifyNotEmpty(stdlib.which(lname))
end

function test_unix_user_execute_only(tc, backend)
tc.assumeFalse(ispc() || isMATLABReleaseOlderThan('R2025a'))
filename = "unix_user_execute_only.txt";

fid = fopen(filename, 'w');
tc.assertGreaterThan(fid, 0)
fclose(fid);

perms = filePermissions(filename);
setPermissions(perms, "UserExecute", false)
setPermissions(perms, "GroupExecute", false)
setPermissions(perms, "OtherExecute", false)
tc.assumeFalse(perms.UserExecute, "Filesystem did not clear execute bits")
tc.verifyFalse(stdlib.is_exe(filename, backend))
tc.verifyEmpty(stdlib.which(filename))

setPermissions(perms, "UserExecute", true)
tc.assumeTrue(perms.UserExecute, "Filesystem did not set the requested execute bit")
tc.verifyTrue(stdlib.is_exe(filename, backend))
tc.verifyNotEmpty(stdlib.which(filename))
end

end
end

%% Helper functions

function y = external_available(backend)
f = str2func("stdlib.has_" + string(backend));
y = f();
end


function f = matlab_path()
f = fullfile(matlabroot, 'bin/matlab');
if ispc()
  f = [f, '.exe'];
end
end
