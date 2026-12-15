"""Inject the v2 plugin into an unpacked Godot Android template."""
from pathlib import Path
import os
import re
import argparse

parser = argparse.ArgumentParser()
parser.add_argument("--release", action="store_true")
args = parser.parse_args()
app = "ca-app-pub-3940256099942544~3347511713"
unit = "ca-app-pub-3940256099942544/5224354917"
if args.release:
    app = os.environ["ADMOB_APP_ID"]
    unit = os.environ["ADMOB_REWARDED_ID"]
    if (not re.fullmatch(r"ca-app-pub-\d{16}~\d{10}", app)
            or not re.fullmatch(r"ca-app-pub-\d{16}/\d{10}", unit)
            or unit[:27] != app[:27] or "3940256099942544" in app):
        raise SystemExit("Provide production AdMob IDs from one publisher.")
root = Path(__file__).resolve().parent.parent / "android/build"
main = root / "src/main"
manifest = main / "AndroidManifest.xml"
src = main / "java"
if not manifest.exists():
    manifest = root / "AndroidManifest.xml"
    src = root / "src"
gradle = root / "build.gradle"
xml = re.sub(r"<!-- CandyAds -->.*?<!-- /CandyAds -->\s*", "", manifest.read_text(), flags=re.S)
if "</application>" not in xml:
    raise SystemExit("Unsupported manifest")
deps = """
dependencies {
    implementation 'com.google.android.gms:play-services-ads:24.7.0'
    implementation 'com.google.android.ump:user-messaging-platform:3.2.0'
}
"""
if deps not in gradle.read_text():
    with gradle.open("a") as f:
        f.write(deps)
manifest.write_text(xml.replace("</application>", f'''<!-- CandyAds -->
        <meta-data android:name="org.godotengine.plugin.v2.CandyAds" android:value="com.maynoirfan.ads.CandyAds"/>
        <meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="{app}"/>
        <!-- /CandyAds -->
    </application>'''))
dest = src / "com/maynoirfan/ads/CandyAds.java"
dest.parent.mkdir(parents=True, exist_ok=True)
dest.write_text(Path(__file__).with_name("CandyAds.java").read_text().replace("__UNIT__", unit))
