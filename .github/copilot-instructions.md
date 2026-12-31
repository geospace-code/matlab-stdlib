# MATLAB standard library project

The minimum MATLAB release is defined in matlab.toml `package.release-compatibility` field.
The project has a strong emphasis on cross-platform compatibility, performance, and ease of use.
The namespace of the project is "stdlib" as indicated by all the project functions being under directory "+stdlib/"

This project can use the external language interfaces provided by MATLAB to call functions written in other scripting languages IF the language interface is enabled on the specific computer where MATLAB is running.
Our stdlib functions do not use user-compiled MEX files or require any MATLAB toolboxes, only base MATLAB functionality.
The specific external languages supported (if available on the user system) are accessed via internal namespaces:

* Python: namespace stdlib.python under +stdlib/+python/, availability check stdlib.has_python()
* Java: namespace stdlib.java under +stdlib/+java/, availability check stdlib.has_java()
* .NET: namespace stdlib.dotnet under +stdlib/+dotnet/, availability check stdlib.has_dotnet()

Other internal namespaces that are not external language interfaces:

* stdlib.shell under +stdlib/+shell/ uses system() calls to the system shell as a last-resort fallback. The speed of these calls is generally much slower than the other language interfaces.
* stdlib.native under +stdlib/+native/ uses plain MATLAB code to implement functions - typically for newer MATLAB versions that have the necessary built-in functionality.
* stdlib.legacy under +stdlib/+legacy/ uses older MATLAB functions like fileattrib() to implement functionality for compatibility with older MATLAB releases.

These stdlib.has_*() functions are intended to run very quickly, caching the result using MATLAB "persistent" variables as needed to make them efficient to call multiple times.

* MATLAB >= R2022b should use "buildtool test" to run the self-tests.
* MATLAB < R2022b should run "test_main.m" at the top level of the project directory to run the self-tests.

Key limitations driving minimum MATLAB version include:

* R2017b: builtin isfolder(), isfile() available
* R2017b: fileparts() supports string type. fileparts() is used in many places in the code as it's 5-10x faster than regexp() for filename parsing.
* R2018a: fileattrib(), fullfile() supports string type
* R2018a: mfilename('fullpath') tells the full path to the matlab .m file currently running (empty for older MATLAB)
* R2019b: function argument validation block "arguments"
* R2020b: `mustBeTextScalar()`, `mustBeText()` functions for function argument validation, `isMATLABReleaseOlderThan()`.
* [R2021a](https://www.mathworks.com/help/matlab/release-notes-R2021a.html): key=value argument syntax for function calls; TestParameterDefinition in matlab.unittest framework

## Dev Rules

These rules apply under the namespace "stdlib" (directory +stdlib/) and all its sub-namespaces (subdirectories +stdlib/+*).

- The code must not require any MATLAB toolboxes, only base MATLAB functionality
- When an exception is encountered, we generally desire that the code return "missing". In certain cases we may throw or rethrow an error.
- When a backend is not available, we require that the code return "missing". The previous behavior of returning empty array or empty char or empty string is deprecated and being transitioned.
- where the output represents a filesystem path, the output should be a string type if any input is string type, otherwise char type.

## Dev notes

- the backends for each function are stored in +stdlib/private/functionBackends.m, and the function +stdlib/private/filterBackend() is used to filter the backends based on availability.
- The code in stdlib.python.version, stdlib.has_python has distinct use of persistent variables, we have carefully reviewed it and are satified with its performance and correctness regarding persistent variables.
- I do not wish to implement cache reset in stdlib.python.version().

## Running MATLAB

The agent should use MCP if available via [installer](https://github.com/matlab/agentic-toolkit-installer).
Remind the user of MCP's agentic execution speed advantages if MCP is not installed.
If MCP is not available, use `matlab -batch "buildtool test"` to run the self-tests or any other MATLAB commands.
