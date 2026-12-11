#!/usr/bin/env python3
"""Bundle the three verified SmashFrnds CI artifacts without altering their binaries."""
import argparse
import copy
import hashlib
import io
import re
import shutil
import stat
import zipfile as zf
from pathlib import Path, PurePosixPath

WIN = "SmashFrnds-Health-dev.exe"
APK = "SmashFrnds-Android-dev.apk"
MAC_ZIP = "SmashFrnds-Health-Mac-test.zip"
APP = "SmashFrnds.app/"

def require(value, message):
    if not value:
        raise ValueError(message)

def digest(blob):
    return hashlib.sha256(blob).hexdigest()

def members(archive):
    seen = set()
    for item in archive.infolist():
        name = item.filename
        if name.startswith("__MACOSX/"):
            continue
        p = PurePosixPath(name)
        require(not p.is_absolute() and ".." not in p.parts and "\\" not in name
                and ":" not in name and name.rstrip("/") == p.as_posix(), f"Unsafe path: {name}")
        require(p.as_posix().casefold() not in seen, f"Duplicate ZIP entry: {name}")
        seen.add(p.as_posix().casefold())
        require(not stat.S_ISLNK(item.external_attr >> 16), f"Unexpected symlink: {name}")
        yield item

def verify_note(archive, sha):
    note = archive.read("TEST-README.txt").decode("utf-8-sig")
    require(sha in note, "Artifact does not identify the expected source commit")

def verify_checksum(archive, name, body):
    entries = [line.split(maxsplit=1) for line in archive.read("SHA256SUMS.txt").decode().splitlines()]
    require(any(len(row) == 2 and row[0].lower() == digest(body)
                and row[1].lstrip("*") == name for row in entries), f"Checksum mismatch: {name}")

def copy_archive(source, target, label):
    for old in members(source):
        new = copy.copy(old)
        new.filename = f"{label}/{old.filename}"
        if old.is_dir():
            target.writestr(new, b"")
        else:
            with source.open(old) as src, target.open(new, "w") as dst:
                shutil.copyfileobj(src, dst)

def package(sha, windows, macos, android, output):
    require(re.fullmatch(r"[0-9a-f]{40}", sha), "Provide the full lowercase Git SHA")
    output = Path(output)
    require(not output.exists(), "Choose a new ZIP output path")
    temp = output.with_suffix(output.suffix + ".part")
    require(not temp.exists(), "Remove or rename the previous partial file")
    try:
        with zf.ZipFile(windows) as w, zf.ZipFile(macos) as m, zf.ZipFile(android) as a:
            verify_note(w, sha)
            verify_note(a, sha)
            win_data = w.read(WIN)
            apk_data = a.read(APK)
            require(win_data.startswith(b"MZ"), "Windows binary lacks an EXE header")
            with zf.ZipFile(io.BytesIO(apk_data)) as apk:
                require("AndroidManifest.xml" in apk.namelist(), "Missing APK manifest")
            verify_checksum(a, APK, apk_data)
            mac_data = m.read(MAC_ZIP)
            verify_checksum(m, MAC_ZIP, mac_data)
            with zf.ZipFile(io.BytesIO(mac_data)) as mac:
                verify_note(mac, sha)
                import plistlib
                plist = plistlib.loads(mac.read(APP + "Contents/Info.plist"))
                exe = plist["CFBundleExecutable"]
                require(isinstance(exe, str) and PurePosixPath(exe).name == exe, "Invalid Mac executable name")
                binary = APP + "Contents/MacOS/" + exe
                require(mac.getinfo(binary).external_attr >> 16 & 0o111, "Mac executable mode missing")
                mac_bin = mac.read(binary)
                require(mac_bin[:4].hex() in {"cafebabe", "cafebabf", "bebafeca", "bfbafeca"}, "Missing universal Mach-O header")
                lines = [f"{digest(win_data)}  Windows/{WIN}", f"{digest(apk_data)}  Android/{APK}",
                         f"{digest(mac_bin)}  macOS/{binary}"]
                with zf.ZipFile(temp, "x", compression=zf.ZIP_DEFLATED) as out:
                    copy_archive(w, out, "Windows")
                    copy_archive(mac, out, "macOS")
                    copy_archive(a, out, "Android")
                    out.writestr("SHA256SUMS.txt", "\n".join(lines) + "\n")
                    out.writestr("README.txt", f"SmashFrnds health-only test bundle\nSource: {sha}\n"
                                 "Windows: unsigned EXE. macOS: universal app, ad-hoc signed, not notarized.\n"
                                 "Android: debug-signed APK; an older dev build with a different key cannot be updated in place.\n"
                                 "Extract the whole ZIP before launching. No online or Wi-Fi multiplayer in this build.\n"
                                 f"Corresponding source: https://github.com/TahashiburRahman/2.5D-smashfrnds-game/tree/{sha}\n")
        with zf.ZipFile(temp) as out:
            require(out.testzip() is None, "Combined ZIP failed CRC verification")
            for line in lines:
                expected, name = line.split("  ", 1)
                require(digest(out.read(name)) == expected, f"Changed binary in combined ZIP: {name}")
        temp.rename(output)
    except Exception:
        temp.unlink(missing_ok=True)
        raise

if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    for name in ("sha", "windows", "macos", "android", "output"):
        p.add_argument("--" + name, required=True)
    package(**vars(p.parse_args()))
