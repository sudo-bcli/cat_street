"""Build committed HEAD for release or preview the working tree with --preview-web."""
import argparse
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import zipfile

if __package__:
    from .test import GODOT, ROOT, check_godot, run, run_tests
else:
    from test import GODOT, ROOT, check_godot, run, run_tests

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


def build(src, out, channels):
    run("git", "archive", "--format=zip", "-o", src / "source.zip", "HEAD")
    with zipfile.ZipFile(src / "source.zip") as archive:
        archive.extractall(src)
    (src / "source.zip").unlink()
    if "web" in channels:
        export_web(src, out)
    desktop = [channel for channel in channels if channel != "web"]
    if desktop:
        write_presets(src)
        export_builds(src, out, desktop)


def prepare_web_copy(source, target):
    """Isolate Web imports from the editor cache and the desktop release."""
    for name in ("project.godot", "export_presets.cfg", "LICENSE", "MUSIC.md"):
        shutil.copyfile(source / name, target / name)
    for folder in ("game", "assets", "tests"):
        shutil.copytree(source / folder, target / folder)

    # The browser downloads the entire PCK before play. Keep pixel sizes, alpha
    # and mipmaps, but spend fewer bytes on textures than in native builds.
    for folder, quality in (("backdrops", 0.86), ("sprites", 0.90), ("cats", 0.75)):
        for image in (target / "assets" / folder).rglob("*.png"):
            if image.name == "Posters.png":
                continue
            # Gradients in the molten core show banding at lower quality.
            value = 0.95 if image.name == "Core.png" else quality
            path = image.with_suffix(".png.import")
            settings = path.read_text(encoding="utf8")
            for key, setting in (("mode", 1), ("lossy_quality", value)):
                settings, count = re.subn(rf"^compress/{key}=[0-9.]+$", f"compress/{key}={setting}",
                                          settings, flags=re.MULTILINE)
                if count != 1:
                    raise RuntimeError(f"Expected one compress/{key} setting in {path}")
            path.write_text(settings, encoding="utf8")


def export_web(source, out):
    with tempfile.TemporaryDirectory() as tmp:
        web = Path(tmp)
        prepare_web_copy(source, web)
        write_presets(web)
        export_builds(web, out, ("web",))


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
    run_tests(src)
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
            for name in ["LICENSE", "MUSIC.md", "assets/fonts/OFL.txt", "assets/fonts/Korean-OFL.txt"]:
                archive.write(src / name, Path(name).name)
        with zipfile.ZipFile(dest) as archive:
            if archive.testzip():
                raise RuntimeError(dest)
            if channel == "mac" and not any(".app/Contents/MacOS/" in f.filename
                    and f.external_attr >> 16 & 0o111 and f.file_size for f in archive.infolist()):
                raise RuntimeError("Missing executable in Mac bundle")
        if channel == "web":
            wasm = binary.with_suffix(".wasm")
            print(f"Web ZIP {dest.stat().st_size / 1e6:.2f} MB, "
                  f"PCK {pack.stat().st_size / 1e6:.2f} MB, WASM {wasm.stat().st_size / 1e6:.2f} MB")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--publish", action="store_true")
    parser.add_argument("--web-only", action="store_true", help="Only build or publish the Web channel")
    parser.add_argument("--preview-web", action="store_true",
                        help="Test and package local Web changes without committing or publishing")
    args = parser.parse_args()
    if args.preview_web and (args.publish or args.web_only):
        parser.error("--preview-web is a local build and cannot be combined with --publish or --web-only")
    channels = ("web",) if args.web_only else tuple(TARGETS)
    version = "web-preview" if args.preview_web else run("git", "rev-parse", "--short", "HEAD")
    check_godot()
    base = ROOT / "build"
    base.mkdir(exist_ok=True)
    out = Path(tempfile.mkdtemp(prefix=version + "-", dir=base))
    print(out, flush=True)
    if args.preview_web:
        export_web(ROOT, out)
        return
    with tempfile.TemporaryDirectory() as tmp:
        build(Path(tmp), out, channels)
    if args.publish:
        for channel in channels:
            subprocess.run([BUTLER, "push", out / f"cat-street-{channel}.zip",
                            f"{GAME}:{channel}", "--userversion", version], check=True)
        subprocess.run([BUTLER, "status", GAME], check=True)


if __name__ == "__main__":
    main()
