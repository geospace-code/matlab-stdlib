# Standard library for MATLAB

[![DOI](https://zenodo.org/badge/273830124.svg)](https://zenodo.org/badge/latestdoi/273830124)
[![View stdlib for Matlab on File Exchange](https://www.mathworks.com/matlabcentral/images/matlab-file-exchange.svg)](https://www.mathworks.com/matlabcentral/fileexchange/78673-stdlib-for-matlab)
[![ci](https://github.com/geospace-code/matlab-stdlib/actions/workflows/ci.yml/badge.svg)](https://github.com/geospace-code/matlab-stdlib/actions/workflows/ci.yml)

MATLAB users coming from other languages will benefit from the functionality contained within this user-developed, unofficial "stdlib" standard library of functions.
These system, filesystem, and HDF5 / HDF4 / NetCDF functions are used by numerous independent projects.

## Self-tests

The self-tests can be run from the top matlab-stdlib/ directory.

MATLAB `>= R2022b`:

```matlab
buildtool test
```

MATLAB `< R2022b`:

```matlab
test_main
```

## External language backends

Our functions that aren't possible in native Matlab code are implemented using Matlab's no-compile
[external language interfaces](https://www.mathworks.com/support/requirements/language-interfaces.html).
The
[API listing](https://geospace-code.github.io/matlab-stdlib/)
"backend" column tells which functions have selectable backend implementations.
By default, when the "backend" is not specified to a function having selectable backend, the algorithm searches for the first available backend and uses that.
See [functionBackends.m](./+stdlib/private/functionBackends.m) for the list of backends available for each function.

MATLAB external backends include:

* [Java](./Readme_java.md): all supported MATLAB releases
* [Python](./Readme_python.md): all supported MATLAB releases with CPU-arch matching Python.
* System shell calls: all supported MATLAB releases. As a backup when the platform doesn't have the primary (faster) methods available, the system shell can be called for some functions.
* [.NET](./Readme_dotnet.md): see the Readme_dotnet.md for details on supported MATLAB releases and .NET Runtime versions.

While we created
[Perl examples](./example/+perl/),
we omitted these from the main library as they are simply a system() call to "perl.exe".

## Zstandard archive extraction

Another first-to-market feature of this stdlib is Zstandard archive extraction support without building MEX code, leveraging external language backends:

* [Python >= 3.14 if Python was built with Zstandard support](https://docs.python.org/3/library/compression.zstd.html)
* [.NET >= 11](https://learn.microsoft.com/en-us/dotnet/api/system.io.compression.zstandarddecoder)
* system shell calls

The function `stdlib.zstandard_extract(archive, outputDir)` can be used to extract `.zst` archives to a specified output directory. It automatically selects the appropriate backend or falls back to system shell calls if necessary.

If using the shell backend is necessary or desired, "zstd" program must be installed:

* Windows: `winget install --id=Meta.Zstandard -e`
* macOS: `brew install zstd`
* Linux: `apt install zstd` or `dnf install zstd`

## Troubleshooting

OpenMP can interfere with MATLAB builtin functions in general, not just with this library.
One can do from MATLAB `edit(fullfile(userpath, 'startup.m'))` to edit the startup file and configure OpenMP settings like:

```matlab
setenv('KMP_INIT_AT_FORK', 'FALSE')
setenv('KMP_DUPLICATE_LIB_OK', 'TRUE')
```

This is what MATLAB Online does. These setenv() are used to avoid crashing Matlab with:

* Windows: OMP: Error #15: Initializing libiomp5md.dll, but found libiomp5md.dll already initialized.
* macOS: OMP: Error #15: Initializing libomp.dylib, but found libomp.dylib already initialized.

## Acknowledgments

Stdlib for MATLAB was partly funded by NASA NNH19ZDA001N-HDEE grant 80NSSC20K0176.
