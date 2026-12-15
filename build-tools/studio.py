"""Package a debug-only Android Studio workspace after Godot exports the game."""
from pathlib import Path
import sys
from zipfile import ZipFile, ZIP_DEFLATED

project = Path(sys.argv[1])
out = Path(sys.argv[2])
assets = project / "src/main/assets"
if not (assets / "project.binary").is_file() or len(list(assets.glob("data/levels/*.json"))) != 50:
    raise SystemExit("Godot export incomplete")
if 'ca-app-pub-3940256099942544~3347511713' not in (project / 'src/main/AndroidManifest.xml').read_text():
    raise SystemExit("Only test ad projects may be shared")
root = "CandyCrash/"
settings = """
export_package_name=com.maynoirfan.candycrash.studio
export_version_code=1
export_version_name=1.0.0-studio
export_version_min_sdk=26
export_version_target_sdk=36
export_enabled_abis=arm64-v8a|armeabi-v7a|x86_64
perform_signing=true
perform_zipalign=true
"""
with ZipFile(out, "w", ZIP_DEFLATED, compresslevel=2) as archive:
    for path in sorted(project.rglob("*")):
        rel = path.relative_to(project)
        if not path.is_file() or path.is_symlink():
            continue
        if rel.parts[0] not in {"gradlew", "gradlew.bat", "gradle", "build.gradle", "config.gradle",
                                 "settings.gradle", "src", "libs", "res", "assetPackInstallTime"}:
            continue
        if "build" in rel.parts or ".gradle" in rel.parts or rel.parts[:2] == ("libs", "release"):
            continue
        if path.suffix in {".jks", ".keystore", ".pem"} or path.name == "local.properties":
            raise SystemExit("Unexpected private build file")
        archive.write(path, root + rel.as_posix())
    archive.writestr(root + "gradle.properties", (project / "gradle.properties").read_text() + settings)
    archive.write(Path(__file__).parents[1] / "docs/ANDROID_STUDIO.md", root + "README.md")
    archive.write(Path(__file__).parents[1] / "ui/font-license.txt", root + "font-license.txt")
