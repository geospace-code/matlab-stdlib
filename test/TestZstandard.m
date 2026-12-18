classdef TestZstandard < StdlibPath

properties (TestParameter)
payload = struct('binary', uint8([0:255, 0:255]), 'empty', uint8.empty)
backend = {"dotnet", "python", "shell"}
archiveName = struct(zst="hello.zst", tar="hello.tar.zst")
end

methods (TestMethodSetup)
function workingDirectory(tc)
tc.applyFixture(matlab.unittest.fixtures.WorkingFolderFixture());
mkdir('output');
end
end

methods (Test)
function extract(tc, payload, backend)
tc.assumeTrue(ismember(backend, stdlib.Backend().select('zstandard_extract')));
tc.writeArchive('data.bin.zst', payload);

[file, b] = stdlib.zstandard_extract('data.bin.zst', 'output', backend);

tc.verifyEqual(file, string(fullfile('output', 'data.bin')))
tc.verifyEqual(b, backend)
tc.verifyEqual(tc.readBytes(fullfile('output', 'data.bin')), payload(:))
tc.verifyTrue(isfile('data.bin.zst'))
end

function preserveExistingFile(tc, backend)
tc.assumeTrue(ismember(backend, stdlib.Backend().select('zstandard_extract')));
tc.writeArchive('data.zst', uint8('new'));
fid = fopen(fullfile('output', 'data'), 'wb');
tc.assertGreaterThan(fid, 0)
fwrite(fid, uint8('original'), 'uint8');
fclose(fid);

tc.verifyThat(@() stdlib.zstandard_extract('data.zst', 'output', backend), ...
  matlab.unittest.constraints.Throws(?MException))

tc.verifyEqual(tc.readBytes(fullfile('output', 'data')), uint8('original').')
tc.verifyNumElements(dir(fullfile('output', '*')), 3)
end

function corruptArchive(tc, backend)
tc.assumeTrue(ismember(backend, stdlib.Backend().select('zstandard_extract')));
fid = fopen('bad.zst', 'wb');
tc.assertGreaterThan(fid, 0)
fwrite(fid, uint8('not a zstandard frame'), 'uint8');
fclose(fid);

switch backend
  case 'dotnet', excp = ?NET.NetException;
  case 'python', excp = ?MException;
  case 'shell', excp = ?MException;
  otherwise, error('unknown backend %s', backend)
end

tc.verifyThat(@() stdlib.zstandard_extract('bad.zst', 'output', backend), ...
  matlab.unittest.constraints.Throws(excp))

tc.verifyFalse(isfile(fullfile('output', 'bad')))
tc.verifyNumElements(dir(fullfile('output', '*')), 2)
delete('bad.zst');
tc.verifyFalse(isfile('bad.zst'))
end

function unavailableBackend(tc, backend)
tc.assumeEmpty(stdlib.Backend().select('zstandard_extract', backend));
fid = fopen('data.zst', 'wb');
tc.assertGreaterThan(fid, 0)
fclose(fid);

[file, b] = stdlib.zstandard_extract('data.zst', 'output', backend);

tc.verifyEqual(file, missing)
tc.verifyEmpty(b)
tc.verifyFalse(isfile(fullfile('output', 'data')))
end

function nonstandardExtension(tc, backend)
tc.assumeTrue(ismember(backend, stdlib.Backend().select('zstandard_extract')));
tc.writeArchive('data.txt', uint8('compressed'));

[file, b] = stdlib.zstandard_extract("data.txt", "output", backend);

tc.verifyEqual(file, string(fullfile('output', 'data')))
tc.verifyEqual(b, backend)
tc.verifyEqual(tc.readBytes(file), uint8('compressed').')
end

function truncatedArchive(tc, backend)
tc.assumeTrue(ismember(backend, stdlib.Backend().select('zstandard_extract')));
frame = uint8([40, 181, 47, 253, 32, 5, 41, 0, 0, 104, 101, 108, 108]);
fid = fopen('truncated.zst', 'wb');
tc.assertGreaterThan(fid, 0)
fwrite(fid, frame, 'uint8');
fclose(fid);

tc.verifyThat(@() stdlib.zstandard_extract('truncated.zst', 'output', backend), ...
  matlab.unittest.constraints.Throws(?MException))
tc.verifyFalse(isfile(fullfile('output', 'truncated')))
tc.verifyNumElements(dir(fullfile('output', '*')), 2)
end

function knownFrame(tc, backend, archiveName)
tc.assumeTrue(ismember(backend, stdlib.Backend().select('zstandard_extract')));
frame = uint8([40, 181, 47, 253, 32, 5, 41, 0, 0, 104, 101, 108, 108, 111]);
fid = fopen(archiveName, 'wb');
tc.assertGreaterThan(fid, 0)
fwrite(fid, frame, 'uint8');
fclose(fid);

[file, b] = stdlib.zstandard_extract(archiveName, "output", backend);

[~, name] = fileparts(archiveName);
tc.verifyEqual(file, fullfile("output", name))
tc.verifyEqual(b, backend)
tc.verifyEqual(tc.readBytes(file), uint8('hello').')
end
end

methods (Access=private)
function writeArchive(tc, archive, payload)
% A single-segment Zstandard frame containing one raw block.
n = uint32(numel(payload));
contentSize = uint8(bitand(bitshift(n, [0, -8, -16, -24]), 255));
blockHeader = uint8(bitand(bitshift(bitshift(n, 3) + 1, [0, -8, -16]), 255));
frame = [uint8([40, 181, 47, 253, 160]), contentSize, blockHeader, payload];
fid = fopen(archive, 'wb');
tc.assertGreaterThan(fid, 0)
cleanup = onCleanup(@() fclose(fid));
fwrite(fid, frame, 'uint8');
end

function data = readBytes(tc, file)
fid = fopen(file, 'rb');
tc.assertGreaterThan(fid, 0)
cleanup = onCleanup(@() fclose(fid));
data = fread(fid, Inf, '*uint8');
data = data(:);
end
end
end
