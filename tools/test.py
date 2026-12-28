"""Run python tools/test.py to import and test the working tree with Godot 4.8."""
import os
from pathlib import Path
import re
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[1]
SCOOP = Path.home() / "scoop/apps/godot/current/godot.exe"
GODOT = os.environ.get("GODOT") or (SCOOP if SCOOP.is_file() else shutil.which("godot") or "godot4")


def run(*args, cwd=ROOT, timeout=None):
    result = subprocess.run(args, cwd=cwd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                            encoding="utf-8", errors="replace", timeout=timeout)
    # A GDScript assertion can abort a function while the process still exits normally.
    error = re.search(r"ERROR:|Assertion failed", result.stdout)
    if result.returncode or error:
        # Include the first error's backtrace, even if it repeats every frame.
        start = result.stdout.rfind("\n", 0, error.start()) + 1 if error else -1500
        raise RuntimeError(result.stdout[start:][:1500])
    return result.stdout.strip()


def check_godot():
    version = run(GODOT, "--version")
    if not version.startswith("4.8."):
        raise RuntimeError(f"Expected Godot 4.8, found {version}. Set GODOT to the executable path.")
    print("Godot", version, flush=True)


def run_tests(src):
    """Use the same suite for a working tree and the clean archive used by release.py."""
    scripts = sorted((src / "tests").glob("Test*.gd"))
    if not scripts:
        raise RuntimeError(f"No tests found in {src / 'tests'}")
    try:
        run(GODOT, "--headless", "--import", cwd=src)
    except RuntimeError as error:
        if "blender.exe --version" not in str(error):
            raise
        run(GODOT, "--headless", "--import", cwd=src)

    for script in scripts:
        path = script.relative_to(src).as_posix()
        extra = ["--", "--all-routes"] if script.stem == "TestFlight" else []
        print("Testing", path, *extra, flush=True)
        # Let each SceneTree call quit(). A frame limit can report success mid-suite.
        output = run(GODOT, "--headless", "--script", f"res://{path}", *extra, cwd=src, timeout=120)
        marker = r"^PASS 18 multi-hop deliveries" if extra else r"^(PASS\b|PROFILE OK:)"
        if not re.search(marker, output, re.MULTILINE):
            raise RuntimeError(f"{path} produced no success marker\n{output[-1000:]}")
    print(f"Passed {len(scripts)} test scripts.", flush=True)


if __name__ == "__main__":
    check_godot()
    run_tests(ROOT)
