"""Run python tools/release.py to build HEAD. Add --publish to upload after checks."""
import argparse
import os
from pathlib import Path
import re
import subprocess
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[1]
GODOT = Path.home() / "scoop/apps/godot/current/godot.exe"
BUTLER = Path(os.environ["LOCALAPPDATA"]) / "CatStreetTools/butler/butler.exe"
GAME = "bcli/cat-street"
TARGETS = {
    "windows": ("Windows Desktop", "CatStreet.exe", "codesign/enable=false"),
    "linux": ("Linux", "CatStreet.x86_64", 'binary_format/architecture="x86_64"'),
    "web": ("Web", "index.html", "variant/thread_support=false"),
    "mac": ("macOS", "CatStreet.zip", '''application/bundle_identifier="io.itch.bcli.catstreet"
application/architecture="universal"
codesign/codesign=1'''),
}


def run(*args, cwd=ROOT):
    result = subprocess.run(args, cwd=cwd, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT, encoding="utf-8", errors="replace")
    if result.returncode or re.search(r"ERROR:|Assertion failed", result.stdout):
        raise RuntimeError("\n".join(line for line in result.stdout.splitlines()
                                     if "ERROR:" in line) or result.stdout[-1000:])
    return result.stdout.strip()


def build(src, out, channels):
    run("git", "archive", "--format=zip", "-o", src / "source.zip", "HEAD")
    with zipfile.ZipFile(src / "source.zip") as archive:
        archive.extractall(src)
    (src / "source.zip").unlink()
    write_presets(src)
    export_builds(src, out, channels)


def write_presets(src):
    # Share the editor's exclusions. Keep dynamically loaded clips and scenery in all builds.
    path = src / "export_presets.cfg"
    exclusions = {line for line in path.read_text(encoding="utf8").splitlines()
                  if line.startswith("exclude_filter=")}
    if len(exclusions) != 1:
        raise RuntimeError("Expected the same exclusions for every editor preset")
    exclude_filter = exclusions.pop()
    presets = []
    for i, (channel, (platform, filename, options)) in enumerate(TARGETS.items()):
        presets.append(f'''[preset.{i}]
name="{channel}"
platform="{platform}"
export_filter="all_resources"
include_filter=""
{exclude_filter}
export_path="../{channel}/{filename}"

[preset.{i}.options]
{options}
''')
    path.write_text("\n".join(presets), encoding="utf8")


def export_builds(src, out, channels):
    try:
        run(GODOT, "--headless", "--import", cwd=src)
    except RuntimeError as error:
        if "blender.exe --version" not in str(error):
            raise
        run(GODOT, "--headless", "--import", cwd=src)
    for test in sorted(src.glob("Test*.gd")):
        extra = ["--", "--all-routes"] if test.stem == "TestFlight" else []
        print("Testing", test.stem, flush=True)
        tests = run(GODOT, "--headless", "--script", f"res://{test.name}",
                    "--quit-after", "600", *extra, cwd=src)
        if "PASS" not in tests and "PROFILE OK" not in tests:
            raise RuntimeError(tests)
    for channel in channels:
        filename = TARGETS[channel][1]
        folder = out / channel
        folder.mkdir()
        binary = folder / filename
        print("Exporting", channel, flush=True)
        run(GODOT, "--headless", "--export-release", channel, binary, cwd=src)
        if channel != "mac":
            pack = binary.with_suffix(".pck")
            if not pack.stat().st_size or not binary.stat().st_size:
                raise RuntimeError(channel)
            if channel == "windows":
                run(binary, "--headless", "--quit-after", "5", cwd=folder)
            else:
                run(GODOT, "--headless", "--main-pack", pack, "--quit-after", "5", cwd=folder)
        dest = out / f"cat-street-{channel}.zip"
        if channel == "mac":
            binary.rename(dest)
            with zipfile.ZipFile(dest) as bundle:
                pack = Path(bundle.extract("Cat Street.app/Contents/Resources/Cat Street.pck", src / ".godot"))
                run(GODOT, "--headless", "--main-pack", pack, "--quit-after", "5", cwd=folder)
        if channel == "web" and "GODOT_THREADS_ENABLED = false" not in binary.read_text(encoding="utf8"):
            raise RuntimeError("Expected a single-threaded web build")
        with zipfile.ZipFile(dest, "a", zipfile.ZIP_DEFLATED) as archive:
            for file in folder.iterdir():
                if file.name.endswith(".console.exe"):
                    continue
                info = zipfile.ZipInfo.from_file(file, file.name)
                if file.suffix == ".x86_64":
                    info.create_system = 3
                    info.external_attr = 0o100755 << 16
                archive.writestr(info, file.read_bytes(), zipfile.ZIP_DEFLATED)
            for name in ["LICENSE", "MUSIC.md", "Asset/Post/OFL.txt", "Asset/Post/Korean-OFL.txt"]:
                archive.write(src / name, Path(name).name)
        with zipfile.ZipFile(dest) as archive:
            if archive.testzip():
                raise RuntimeError(dest)
            if channel == "mac" and not any(".app/Contents/MacOS/" in f.filename
                    and f.external_attr >> 16 & 0o111 and f.file_size for f in archive.infolist()):
                raise RuntimeError("Missing executable in Mac bundle")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--publish", action="store_true")
    parser.add_argument("--web-only", action="store_true", help="Only build or publish the Web channel")
    args = parser.parse_args()
    channels = ("web",) if args.web_only else tuple(TARGETS)
    version = run("git", "rev-parse", "--short", "HEAD")
    if not run(GODOT, "--version").startswith("4.8."):
        raise RuntimeError("Expected Godot 4.8")
    base = ROOT / "build"
    base.mkdir(exist_ok=True)
    out = Path(tempfile.mkdtemp(prefix=version + "-", dir=base))
    print(out, flush=True)
    with tempfile.TemporaryDirectory() as tmp:
        build(Path(tmp), out, channels)
    if args.publish:
        for channel in channels:
            subprocess.run([BUTLER, "push", out / f"cat-street-{channel}.zip",
                            f"{GAME}:{channel}", "--userversion", version], check=True)
        subprocess.run([BUTLER, "status", GAME], check=True)


if __name__ == "__main__":
    main()
