classdef TestExists < WorkingClassDir

properties (TestParameter)
Ps = {{pwd(), true}, ...
  {[mfilename('fullpath'), '.m'], true}, ...
  {[fileparts(mfilename('fullpath')), '/../Readme.md'], true}, ...
  }
B_is_char_device = {'python', 'shell'}
backend = {'legacy', 'native'}
end

methods (Test)

function test_is_readable_not_exist(tc, backend)
if backend == "native"
  tc.assumeFalse(isMATLABReleaseOlderThan('R2025a'))
end
e = 'MATLAB:validators:mustBeFileOrFolder';
tc.verifyError(@() stdlib.is_readable('', backend), e)
tc.verifyError(@() stdlib.is_readable('not-here', backend), e)
end

function test_is_writable_not_exist(tc, backend)
if backend == "native"
  tc.assumeFalse(isMATLABReleaseOlderThan('R2025a'))
end
e = 'MATLAB:validators:mustBeFileOrFolder';
tc.verifyError(@() stdlib.is_writable('', backend), e)
tc.verifyError(@() stdlib.is_writable('not-here', backend), e)
end

function test_exists(tc, Ps)
r = stdlib.exists(Ps{1});
tc.verifyEqual(r, Ps{2}, Ps{1})

r = stdlib.exists(string(Ps{1}));
tc.verifyEqual(r, Ps{2})
end

function test_not_exists(tc)
tc.verifyFalse(stdlib.exists(''))
tc.verifyFalse(stdlib.exists(tempname()))
end

function test_is_readable(tc, Ps, backend)
if backend == "native"
  tc.assumeFalse(isMATLABReleaseOlderThan('R2025a'))
end

r = stdlib.is_readable(Ps{1}, backend);
tc.verifyEqual(r, Ps{2})

s = string(Ps{1});
r = stdlib.is_readable(s, backend);
tc.verifyEqual(r, Ps{2});
end

function test_is_writable(tc, Ps, backend)
if backend == "native"
  tc.assumeFalse(isMATLABReleaseOlderThan('R2025a'))
end

r = stdlib.is_writable(Ps{1}, backend);
tc.verifyEqual(r, Ps{2})

s = string(Ps{1});
r = stdlib.is_writable(s, backend);
tc.verifyEqual(r, Ps{2});
end

function test_is_char_device(tc, B_is_char_device)
% /dev/stdin may not be available on CI systems
n = stdlib.null_file();

[r, b] = stdlib.is_char_device(n, B_is_char_device);

if ismember(B_is_char_device, stdlib.Backend().select('is_char_device'))
  tc.assertMatches(b, B_is_char_device)
  tc.assertClass(r, 'logical')
  tc.verifyTrue(r, n)

  tc.verifyTrue(stdlib.is_char_device(string(n), B_is_char_device))
else
  tc.verifyEqual(r, missing)
end
end

end


methods (Test, TestTags = {'R2025a'})

function test_is_readable_array(tc, Ps)
tc.assumeFalse(isMATLABReleaseOlderThan('R2025a'))
s = string(Ps{1});
r = stdlib.is_readable([s, s]);
tc.verifyEqual(r, [Ps{2}, Ps{2}]);

r = stdlib.is_readable([s; s]);
tc.verifyEqual(r, [Ps{2}; Ps{2}]);
end

function test_is_writable_array(tc, Ps)
tc.assumeFalse(isMATLABReleaseOlderThan('R2025a'))
s = string(Ps{1});
r = stdlib.is_writable([s, s]);
tc.verifyEqual(r, [Ps{2}, Ps{2}]);

r = stdlib.is_writable([s; s]);
tc.verifyEqual(r, [Ps{2}; Ps{2}]);
end

end


methods (Test, TestTags = {'windows'})

function test_is_readable_windows(tc)
tc.assumeTrue(ispc())
tc.verifyTrue(stdlib.is_readable(getenv('SystemDrive')))
end

function test_is_writable_windows(tc)
tc.assumeTrue(ispc())
tc.verifyTrue(stdlib.is_writable(getenv('SystemDrive')))
end

end

end
