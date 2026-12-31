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
execute_class = {'UserExecute', 'GroupExecute', 'OtherExecute'};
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

function test_unix_user_execute_only(tc, backend, execute_class)
tc.assumeFalse(ispc() || isMATLABReleaseOlderThan('R2025a'))
filename = tempname();
fid = fopen(filename, 'w');
tc.assertGreaterThan(fid, 0)
fclose(fid);
tc.addTeardown(@delete, filename)

perms = filePermissions(filename);
setPermissions(perms, ["UserExecute", "GroupExecute", "OtherExecute"], [false, false, false])
tc.assumeFalse(perms.UserExecute || perms.GroupExecute || perms.OtherExecute, "Filesystem did not clear execute bits")
tc.verifyFalse(stdlib.is_exe(filename, backend))
tc.verifyEmpty(stdlib.which(filename))

setPermissions(perms, execute_class, true)
tc.assumeTrue(perms.(execute_class), "Filesystem did not set the requested execute bit")
tc.assumeEqual(sum([perms.UserExecute, perms.GroupExecute, perms.OtherExecute]), 1, ...
  "Filesystem did not set exactly one execute bit")
expected = strcmp(execute_class, 'UserExecute');
tc.verifyEqual(stdlib.is_exe(filename, backend), expected)
tc.verifyEqual(~isempty(stdlib.which(filename)), expected)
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
