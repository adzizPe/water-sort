"""Use Flutter's bundled Roboto locally in the browser preview."""
import json
import shutil
from pathlib import Path

source = Path(shutil.which("flutter")).resolve().parent / "cache/artifacts/material_fonts"
root = Path("build/web/assets")
manifest = root / "FontManifest.json"
families = json.loads(manifest.read_text())
if not any(f["family"] == "Roboto" for f in families):
    fonts = []
    for style, weight in [("regular", 400), ("bold", 700), ("black", 900)]:
        name = f"roboto-{style}.ttf"
        shutil.copyfile(source / name, root / "fonts" / name)
        fonts.append({"asset": "fonts/" + name, "weight": weight})
    shutil.copyfile(source / "roboto_license.txt", root / "fonts/roboto_license.txt")
    families.append({"family": "Roboto", "fonts": fonts})
    manifest.write_text(json.dumps(families))
