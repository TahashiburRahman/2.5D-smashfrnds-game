#!/usr/bin/env python3
"""Run the Godot LAN protocol in two independent processes on loopback."""
import argparse
import queue
import threading
import os
from pathlib import Path
import socket
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
MARKER = "SMASHFRNDS_LAN_LISTENING"


def run(engine: str, scene: str, touch_match: bool = False, extra: str = "") -> None:
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as probe:
        probe.bind(("127.0.0.1", 0))
        port = str(probe.getsockname()[1])
    command = [engine, "--headless", "--path", str(ROOT), "--script", f"tests/lan_{scene}_peer.gd", "--"]
    optional = ["--smashfrnds-lan-preview"] if scene in ("match","finisher","regen","joystick","roster") else []
    if scene == "joystick" or touch_match and scene in ("match","finisher","regen"):
        optional.append("--touch-match")
    if extra:
        optional.append(extra)
    with subprocess.Popen(command + ["host", port] + optional, stdout=subprocess.PIPE, stderr=subprocess.STDOUT) as host:
        try:
            # A reader thread also works with Windows subprocess pipes.
            lines: queue.Queue[bytes] = queue.Queue()
            assert host.stdout

            def read_host() -> None:
                for line in host.stdout:
                    lines.put(line)

            reader = threading.Thread(target=read_host, daemon=True)
            reader.start()
            host_prefix = []
            while True:
                try:
                    line = lines.get(timeout=7).decode(errors="replace")
                except queue.Empty:
                    raise RuntimeError("LAN host did not listen: " + "".join(host_prefix)) from None
                host_prefix.append(line)
                if MARKER in line:
                    break
                if host.poll() is not None:
                    raise RuntimeError("LAN host exited before listening: " + "".join(host_prefix))
            guest = subprocess.run(command + ["client", port] + optional, capture_output=True, timeout=12, text=True, errors="replace")
            host.wait(timeout=12)
            # Reader can finish after process exit; join before reading its queue.
            reader.join(timeout=1)
            host_output = "".join(host_prefix) + "".join(lines.get_nowait().decode(errors="replace") for _ in range(lines.qsize()))
            print(host_output + guest.stdout + guest.stderr, end="")
            for role, rc, output in [("host", host.returncode, host_output), ("client", guest.returncode, guest.stdout)]:
                if rc or f"role={role} checks=" not in output or "failures=0" not in output:
                    raise RuntimeError(f"LAN {role} did not pass: {rc}")
        finally:
            if host.poll() is None:
                host.kill()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default=os.getenv("GODOT", "godot"))
    parser.add_argument("--probe", choices=("session", "match", "both", "finisher", "regen", "joystick", "roster"), default="both")
    parser.add_argument("--touch-match", action="store_true", help="Simulate the Android HUD on the match client")
    parser.add_argument("--expanded", action="store_true", help="Run Ferry Ghat with heal off and Storm Observatory with heal on")
    args = parser.parse_args()
    try:
        for scene in ("session", "match") if args.probe == "both" else (args.probe,):
            run(args.godot, scene, args.touch_match)
            if args.expanded and scene == "match":
                for extra in ("--expanded-no-heal", "--expanded-heal"):
                    print(f"LAN scenario: {extra}", flush=True)
                    run(args.godot, scene, args.touch_match, extra)
    except (RuntimeError, subprocess.TimeoutExpired, TimeoutError) as error:
        sys.exit(str(error))
