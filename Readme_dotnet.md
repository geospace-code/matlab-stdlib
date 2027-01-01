# .NET from Matlab

The .NET runtime architecture must match MATLAB.
For example, on Windows MATLAB on ARM64 computer currently requires an x64 .NET runtime since MATLAB uses PRISM emulation on an ARM64 computer.
If environment variable `DOTNET_ROOT` is set in `startup.m`, it must point to the matching .NET installation.

[.NET](https://www.mathworks.com/help/matlab/call-net-from-matlab.html)
support in MATLAB when a compatible
[.NET Runtime is installed](https://www.scivision.dev/matlab-dotnet-linux-macos)
includes:

* Windows: all supported Matlab releases
* Linux or macOS: R2024b and newer

Wherever you see the variable `dotnetVersion` put the desired major version e.g. `11` of the installed .NET Runtime, found from:

```powershell
dotnet --list-runtimes
```

## macOS .NET with Matlab

Using [Homebrew to install .NET](https://formulae.brew.sh/cask/dotnet-runtime#default):

```sh
brew install dotnet-runtime
```

in Matlab

```matlab
edit(fullfile(userpath, 'startup.m'))
```

add the line obtained from `dotnet --list-runtimes` and/or `realpath $(which dotnet)`, the directory where executable "dotnet" is.

```matlab
setenv('DOTNET_ROOT', '/usr/local/share/dotnet')
```

restart Matlab, then issue the one-time setup command
[dotnetenv](https://www.mathworks.com/help/matlab/ref/dotnetenv.html)

```matlab
dotnetenv("core", Version=dotnetVersion)
```

## Windows .NET with Matlab

Windows normally has .NET already available with Matlab, but it may be an old .NET version lacking newer features.
A current .NET Runtime can be installed using winget

```powershell
winget search Microsoft.DotNet.DesktopRuntime
```

Suppose version 11 is desired.
If on an ARM64 machine and MATLAB is still using PRISM emulation, ensure that the installed .NET Runtime matches the architecture required by MATLAB (x64).
Supposing MATLAB `computer('arch')` returns `'win64'`, then the installed .NET Runtime should be x64 to match the PRISM emulation requirement.

```pwsh
winget install --id Microsoft.DotNet.DesktopRuntime.11 --exact --architecture x64
```

Find the installed .NET dotnet.exe location `dotnet --list-runtimes` or `where.exe dotnet` on Windows, then note the directory and use it in Matlab:

```matlab
edit(fullfile(userpath, 'startup.m'))
```

add the dotnet.exe directory to the `DOTNET_ROOT` environment variable, for example:

```matlab
setenv('DOTNET_ROOT', fullfile(getenv('ProgramFiles'), 'dotnet', 'x64'))
```

restart Matlab, then issue the one-time setup command

```matlab
dotnetenv("core", Version=dotnetVersion)
```

## Linux .NET with MATLAB

Use a package manager like `apt`, `dnf`, or
[snap](https://learn.microsoft.com/en-us/dotnet/core/install/linux-snap-runtime)
to install the .NET Runtime on Linux.

```sh
snap install dotnet-runtime-110
```

```matlab
edit(fullfile(userpath, 'startup.m'))
```

add the dotnet.exe directory to the `DOTNET_ROOT` environment variable, for example:

```matlab
setenv('DOTNET_ROOT', '/snap/dotnet-runtime-110/current/usr/lib/dotnet/')
```
