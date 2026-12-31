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
};
backend = {'legacy', 'native'};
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

function test_windows_readable_without_executable_suffix_native(tc)
tc.assumeTrue(ispc() && ~isMATLABReleaseOlderThan('R2025a'))
fid = fopen('readable.txt', 'w');
tc.assertGreaterThan(fid, 0)
fclose(fid);
tc.verifyTrue(stdlib.is_exe('readable.txt', 'native'))
end

function test_windows_readable_without_executable_suffix_legacy(tc)
tc.assumeTrue(ispc())
fid = fopen('readable-legacy.txt', 'w');
tc.assertGreaterThan(fid, 0)
fclose(fid);
tc.verifyTrue(stdlib.is_exe('readable-legacy.txt', 'legacy'))
end

function test_unix_user_execute_only(tc, backend)
tc.assumeFalse(ispc() || isMATLABReleaseOlderThan('R2025a'))
filename = "unix_user_execute_only.txt";

fid = fopen(filename, 'w');
tc.assertGreaterThan(fid, 0)
fclose(fid);

perms = filePermissions(filename);
setPermissions(perms, "UserExecute", false)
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

function f = matlab_path()
f = fullfile(matlabroot, 'bin/matlab');
if ispc()
  f = [f, '.exe'];
end
end
