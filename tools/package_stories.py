"""Kopira samo gotove priče, izvan Godotovog početnog paketa."""
import pathlib
import re
import shutil
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
stories = ROOT / "stories"
game = (ROOT / "autoload/game.gd").read_text(encoding="utf-8")
keys = re.findall(r'"friend": "(\w+)"', game)
babies = re.search(r'const BABIES := \{([^}]+)\}', game)
keys += re.findall(r'"(\w+)":', babies.group(1))
dest = pathlib.Path(sys.argv[1]) / "stories"
dest.mkdir(parents=True, exist_ok=True)
for key in keys:
    audio = stories / "audio" / (key + ".ogg")
    if not (stories / (key + ".md")).is_file() or not audio.is_file():
        sys.exit("Nedostaje priča za " + key)
    if not 100000 < audio.stat().st_size < 4000000:
        sys.exit("Proveri veličinu snimka za " + key)
    shutil.copyfile(audio, dest / audio.name)
print("Broj priča u veb izdanju", len(keys))
