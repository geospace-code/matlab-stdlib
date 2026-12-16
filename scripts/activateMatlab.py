#!/usr/bin/env python3
"""
When institutional network Matlab licenses are renewed,
Matlab might not be startable to reactivate the license.
Hence we have a convenient Python script to find the MathWorksProductAuthorizer
program used to re-activate the Matlab license.

After running the MathWorksProductAuthorizer executable found by this script,
Matlab should be able to start again.
If license error 5201 still occurs upon starting Matlab, try rebooting the computer.
This might be necessary because the Matlab service might be used in the background by other programs
like Visual Studio Code or JupyterLab.
"""

import shutil
import os
import argparse
from pathlib import Path
import logging
import platform
import xml.etree.ElementTree as ET


def _registry_search(release: str) -> Path | None:

    import winreg

    try:
        # must use "\" as path separator in Windows registry
        matlab_path = winreg.QueryValue(
            winreg.HKEY_LOCAL_MACHINE,
            rf"SOFTWARE\MathWorks\{release}\MATLAB",
        )

        return Path(matlab_path)
    except (AttributeError, OSError) as e:
        logging.debug(
            f"Registry key not found {e}, falling back to ProgramFiles search."
        )
        return None


def _windows_search(release: str | None) -> Path | None:
    """Look at Windows registry, Program Files, Path for Matlab installation."""

    if release and (p := _registry_search(release)) and p.is_dir():
        logging.info(f"Using Matlab from registry: {p}")
        return p

    if r := os.environ.get("ProgramFiles"):
        matlab_root = Path(r) / "MATLAB"
        if release is not None:
            candidates = [matlab_root / release]
        else:
            candidates = sorted(matlab_root.glob("R*"), reverse=True)

        for candidate in candidates:
            if (p := candidate / "bin/win64").is_dir():
                logging.info(f"Using Matlab from ProgramFiles: {p}")
                return p

    tail = "win64"

    if r := shutil.which("matlab"):
        if (p := Path(r).resolve().parent / tail).is_dir():
            logging.info(f"Using Matlab from PATH: {p}")
            return p

    return None


def _macos_search(release: str | None) -> Path | None:
    """Search for Matlab in common macOS application directories."""

    arch = platform.machine()
    match arch:
        case "x86_64":
            tail = "maci64"
        case "arm64":
            tail = "maca64"
        case _:
            raise SystemExit(f"ERROR: Unsupported architecture for macOS {arch}.")

    roots = ["~/Applications", "/Applications"]
    for root in roots:
        root_path = Path(root).expanduser()
        if release is not None:
            candidates = [root_path / f"MATLAB_{release}.app"]
        else:
            candidates = sorted(root_path.glob("MATLAB_*.app"), reverse=True)

        for candidate in candidates:
            if (p := candidate / "bin" / tail).is_dir():
                return p

    if (r := shutil.which("matlab")) is not None:
        if (p := Path(r).resolve().parent / tail).is_dir():
            logging.info(f"Using Matlab from PATH: {p}")
            return p

    return None


def _linux_search() -> Path | None:

    tail = "glnxa64"

    if (r := shutil.which("matlab")) is not None:
        if (p := Path(r).resolve().parent / tail).is_dir():
            logging.info(f"Using Matlab from PATH: {p}")
            return p

    return None


def read_release(matlab_binpath: Path, release: str | None = None) -> str | None:
    """
    Read the Matlab release with VersionInfo.xml
    """

    for p in [matlab_binpath, matlab_binpath.parent, matlab_binpath.parent.parent]:
        if (xml_path := p / "VersionInfo.xml").is_file():
            break
    else:
        return None

    try:
        tree = ET.parse(xml_path)
        root = tree.getroot()
        if root.tag != "MathWorks_version_info":
            logging.error(
                f"Expected root element 'MathWorks_version_info', found '{root.tag}'"
            )
            return None

        release_element = root.find("release")
        if release_element is None or release_element.text is None:
            logging.error(
                f"Could not find release information in VersionInfo.xml under {xml_path} {root.tag}"
            )
            return None
        release_name = release_element.text.strip()

        if release is None or release_name.startswith(release):
            logging.info(f"Found MATLAB {release_name} in {xml_path}")
            return release_name
        else:
            logging.warning(
                f"MATLAB {release_name} does not match requested {release}."
            )
            return None
    except ET.ParseError as e:
        logging.error(f"Failed to parse VersionInfo.xml: {e}")
        return None


def find_matlab_exe(name: str, release: str | None = None) -> str | None:
    """
    Fallback to PATH if the platform-specific search fails.
    Linux doesn't have a platform-specific search.
    """

    mr = None

    match os.name:
        case "nt":
            mr = _windows_search(release)
        case "darwin":
            mr = _macos_search(release)
        case _:
            mr = _linux_search()

    if mr is not None and name in {"mexext", "matlab", "matlab_jenv"}:
        mr = mr.parent

    logging.info(f"Searching {mr} for {name}")

    return shutil.which(name, path=mr)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(
        description="Find the MathWorksProductAuthorizer executable."
    )
    parser.add_argument(
        "-r",
        "--release",
        help="Specify the MATLAB version to search for (e.g., R2027a)",
    )
    parser.add_argument(
        "-n",
        "--name",
        default="MathWorksProductAuthorizer",
        help="Name of the executable to search for (default: MathWorksProductAuthorizer)",
    )
    parser.add_argument(
        "-v", "--verbose", action="store_true", help="Enable verbose output"
    )
    args = parser.parse_args()

    if args.verbose:
        logging.basicConfig(level=logging.DEBUG)

    if (exe := find_matlab_exe(args.name, args.release)) and (
        release := read_release(Path(exe).parent, args.release)
    ):
        print(f"MATLAB {release} '{args.name}' executable found:")
        print(exe)
        raise SystemExit()

    if exe is None:
        raise SystemExit(
            f"Could not find {args.name} for release {args.release or 'any release'}."
        )

    raise SystemExit(
        f"Matlab release {args.release or 'any release'} was not found under "
        f"{Path(exe).parent}."
    )
