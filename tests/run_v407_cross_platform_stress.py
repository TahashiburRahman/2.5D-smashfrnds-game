import os
import pathlib
import platform
import stat
import subprocess
import urllib.request
import zipfile

name = platform.system()
assets = {
    "Linux": ("Godot_v4.3-stable_linux.x86_64.zip", "Godot_v4.3-stable_linux.x86_64"),
    "Windows": ("Godot_v4.3-stable_win64.exe.zip", "Godot_v4.3-stable_win64_console.exe"),
    "Darwin": ("Godot_v4.3-stable_macos.universal.zip", "Godot.app/Contents/MacOS/Godot"),
}
archive, binary = assets[name]
temp = pathlib.Path(os.environ["RUNNER_TEMP"])
target = temp / "audit-engine"
target.mkdir()
url = "https://github.com/godotengine/godot-builds/releases/download/4.3-stable/" + archive
urllib.request.urlretrieve(url, target / "editor.zip")
with zipfile.ZipFile(target / "editor.zip") as z:
    z.extractall(target)
godot = target / binary
godot.chmod(godot.stat().st_mode | stat.S_IXUSR)
report = pathlib.Path("audit-results")
report.mkdir()
def run(log, args, timeout):
    with (report / log).open("wb") as file:
        code = subprocess.run([str(godot), "--headless", "--path", ".", *args],
                              stdout=file, stderr=subprocess.STDOUT, timeout=timeout).returncode
    out = (report / log).read_text(encoding="utf-8", errors="replace")
    print(out[-16000:], flush=True)
    if code or any(s in out for s in ("SCRIPT ERROR", "Parse Error", "ERROR:")):
        raise SystemExit(f"{log} did not pass (exit={code})")
    return out

run("import.log", ["--editor", "--import"], 240)
out = run("matchups.log", ["--fixed-fps", "60", "--script", "res://tests/v407_cross_platform_stress.gd"], 1200)
if "CROSS_AUDIT_RESULT rounds=605 failures=0" not in out:
    raise SystemExit("Missing 605-round success marker")
