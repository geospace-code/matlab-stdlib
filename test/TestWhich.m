classdef (TestTags = {'impure'}) TestWhich < StdlibPath

properties (TestParameter)
mexe = {[matlabroot '/bin/matlab'], ...
        fullfile(matlabroot, 'bin/matlab')}
backend = {'legacy', 'native'}
end

methods(TestMethodSetup)
function test_dirs(tc)
tc.applyFixture(matlab.unittest.fixtures.WorkingFolderFixture());
end
end


methods (Test)

function test_which_name(tc)

tc.verifyEmpty(stdlib.which(tempname()))

if ispc()
  names = ["pwsh", "pwsh.exe"];
else
  names = "ls";
end
%% which: Matlab in environment variable PATH
% MacOS Matlab does not source .zshrc so Matlab is not on internal Matlab PATH
% Unix-like OS may have Matlab as alias which is not visible to
% stdlib.which()
% virus scanners may block stdlib.which("cmd.exe") on Windows
for n = names
  exe = stdlib.which(n);
  tc.verifyNotEmpty(exe, "Executable not found: " + n)
  tc.verifyTrue(stdlib.is_exe(exe), "Executable is not executable: " + n)
end

end


function test_which_absolute(tc, mexe)

r = mexe;
if ispc()
  r = [r, '.exe'];
end

tc.assumeTrue(stdlib.is_exe(r))

tc.verifyGreaterThan(strlength(stdlib.which(r)), 0, "Expected which(" + r + " ) to find " + r)
tc.verifyGreaterThan(strlength(stdlib.which(mexe)), 0, "Expected which(" + mexe + ") to find " + r)
end


function test_which_onepath(tc)
tc.verifyNotEmpty(stdlib.which('matlab', fullfile(matlabroot, 'bin')), ...
    "Matlab not found by which() given specific path=")
end


function test_which_multipath(tc)
paths = split(string(getenv('PATH')), pathsep);
paths(end+1) = fullfile(matlabroot, 'bin');

tc.verifyNotEmpty(stdlib.which('matlab', paths), "Matlab not found by which()")
end

function test_which_windows_pathext(tc)
tc.assumeTrue(ispc())
tc.applyFixture(matlab.unittest.fixtures.EnvironmentVariableFixture('PATHEXT', '.exe;.cmd;;.CUSTOM'));
mkdir('bin')
binDir = fullfile(string(pwd()), "bin");
fid = fopen(fullfile(binDir, 'candidate.EXE'), 'w');
tc.assertGreaterThan(fid, 0)
fclose(fid);
fid = fopen(fullfile(binDir, 'candidate.ex'), 'w');
tc.assertGreaterThan(fid, 0)
fclose(fid);
fid = fopen(fullfile(binDir, 'candidate.txt'), 'w');
tc.assertGreaterThan(fid, 0)
fclose(fid);
fid = fopen(fullfile(binDir, 'candidate.custom'), 'w');
tc.assertGreaterThan(fid, 0)
fclose(fid);

tc.verifyEqual(stdlib.which('candidate.EXE', binDir), fullfile(binDir, 'candidate.EXE'))
tc.verifyEqual(stdlib.which('candidate.EXE', binDir, true), fullfile(binDir, 'candidate.EXE'))
tc.verifyEqual(stdlib.which('candidate.custom', binDir), fullfile(binDir, 'candidate.custom'))
tc.verifyEmpty(stdlib.which('candidate.ex', binDir))
tc.verifyEmpty(stdlib.which('candidate.txt', binDir))
tc.verifyEmpty(stdlib.which(fullfile(binDir, 'candidate.txt')))
end

function test_which_windows_default_pathext(tc)
tc.assumeTrue(ispc())
tc.applyFixture(matlab.unittest.fixtures.EnvironmentVariableFixture('PATHEXT', ''));
mkdir('bin')
binDir = fullfile(string(pwd()), "bin");
fid = fopen(fullfile(binDir, 'default.EXE'), 'w');
tc.assertGreaterThan(fid, 0)
fclose(fid);
fid = fopen(fullfile(binDir, 'default.txt'), 'w');
tc.assertGreaterThan(fid, 0)
fclose(fid);

tc.verifyEqual(stdlib.which('default.EXE', binDir), fullfile(binDir, 'default.EXE'))
tc.verifyEmpty(stdlib.which('default.txt', binDir))
end


function test_which_symlink(tc, backend)

if backend == "native"
  tc.assumeFalse(isMATLABReleaseOlderThan('R2025a'))
end

binDir = fullfile(pwd(), "bin");
mkdir(binDir)

target = fullfile(matlabroot, "bin", "matlab");
if ispc()
  target = target + ".exe";
end
tc.assertThat(target, matlab.unittest.constraints.IsFile)

lname = "linked-exe";
cname = "linked-chain";
link = fullfile(binDir, lname);
chain = fullfile(binDir, cname);
if ispc()
  link = link + ".exe";
  chain = chain + ".exe";
end
tc.assertTrue(stdlib.create_symlink(target, link))
tc.assertTrue(stdlib.create_symlink(link, chain))

tc.verifyTrue(stdlib.is_exe(link, backend))
tc.verifyTrue(stdlib.is_exe(chain, backend))
tc.verifyEqual(stdlib.which(lname, binDir), link)
tc.verifyEqual(stdlib.which(lname, [binDir, binDir], true), [link, link])
tc.verifyEqual(stdlib.which(chain), chain)

end

end


methods(Test, TestTags={'R2023a'})
function testWhichNoPath(tc)
tc.assumeFalse(isMATLABReleaseOlderThan('R2023a'), "which() with no path requires Matlab >= R2023a")
fx = matlab.unittest.fixtures.EnvironmentVariableFixture('PATH', '');
tc.applyFixture(fx)

tc.verifyEmpty(stdlib.which('matlab'), "Matlab found by which() given empty path")
tc.verifyNotEmpty(stdlib.which('matlab', [matlabroot, '/bin']))
end
end


methods(Test, TestTags={'R2025a'})

function test_which_nonexe_symlink(tc)
tc.assumeFalse(ispc() || isMATLABReleaseOlderThan('R2025a'))

binDir = fullfile(pwd(), "bin");
mkdir(binDir)

nonexe = fullfile(binDir, 'non-executable');
fid = fopen(nonexe, 'w');
tc.assertGreaterThan(fid, 0)
fclose(fid);

p = filePermissions(nonexe);
setPermissions(p, "UserExecute", false)
setPermissions(p, "GroupExecute", false)
setPermissions(p, "OtherExecute", false)
nonexeLink = fullfile(binDir, 'linked-non-executable');
createSymbolicLink(nonexeLink, nonexe)

tc.verifyFalse(stdlib.is_exe(nonexeLink))
tc.verifyEmpty(stdlib.which("linked-non-executable", binDir))

end
end

end
