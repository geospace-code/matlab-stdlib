from pathlib import Path
import xml.etree.ElementTree as ET

import activateMatlab


def _write_version_info(path: Path, release: str) -> None:
    root = ET.Element("MathWorks_version_info")
    ET.SubElement(root, "release").text = release
    ET.ElementTree(root).write(path / "VersionInfo.xml")


def test_read_release_accepts_any_release(tmp_path: Path) -> None:
    _write_version_info(tmp_path, "R2026a")

    assert activateMatlab.read_release(tmp_path, None) == "R2026a"


def test_read_release_rejects_mismatched_release(tmp_path: Path) -> None:
    _write_version_info(tmp_path, "R2025b")

    assert activateMatlab.read_release(tmp_path, "R2026a") is None
