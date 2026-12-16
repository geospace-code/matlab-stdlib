"""
get Matlab version by parsing VersionInfo.xml
This file is present back to at least Matlab R2016a
This is much faster than running `matlab -batch "disp(version)"` and parsing the output,
which can take several to tens of seconds to start up Matlab.
"""

import argparse
from pathlib import Path

from activateMatlab import read_release, find_matlab_exe


if __name__ == "__main__":
    parser = argparse.ArgumentParser(
        description="Get MATLAB version from VersionInfo.xml"
    )
    parser.add_argument("matlab_root", nargs="?", help="Path to MATLAB root directory")
    args = parser.parse_args()

    root = Path(args.matlab_root) if args.matlab_root else Path(find_matlab_exe("matlab")).parent

    print(read_release(root))
