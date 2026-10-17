#!/bin/sh
# Remove the Waybar chip, the window rule, and the launcher symlink.
# Notes in $XDG_DATA_HOME/gkeep stay on disk.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 - "$ROOT" <<'PY'
import sys
from pathlib import Path

root = Path(sys.argv[1]).resolve()
home = Path.home()

link = home / ".local" / "bin" / "gkeep"
if link.is_symlink():
    target = link.resolve()
    if target == (root / "bin" / "gkeep").resolve():
        link.unlink()
        print(f"removed {link}")

waybar = home / ".config" / "waybar" / "config.jsonc"
if waybar.exists():
    text = waybar.read_text()
    original = text
    text = text.replace('\n    "custom/gkeep",', "\n")
    start = text.find('  "custom/gkeep": {')
    if start != -1:
        end = text.find("\n  }", start)
        if end != -1:
            text = text[:start] + text[end + 4 :]
            if text.startswith("\n"):
                pass
    if text != original:
        waybar.write_text(text)
        print(f"removed custom/gkeep from {waybar}")

css = home / ".config" / "waybar" / "style.css"
if css.exists():
    style = css.read_text()
    marker = "\n#custom-gkeep {"
    if marker in style:
        style = style.split(marker, 1)[0].rstrip() + "\n"
        css.write_text(style)
        print(f"removed #custom-gkeep from {css}")

hypr_main = home / ".config" / "hypr" / "hyprland.conf"
if hypr_main.exists():
    lines = hypr_main.read_text().splitlines(keepends=True)
    kept = [line for line in lines if "hypr/gkeep.conf" not in line and line.strip() != "# gkeep local notes"]
    if kept != lines:
        hypr_main.write_text("".join(kept))
        print(f"removed gkeep source from {hypr_main}")

hypr_rule = home / ".config" / "hypr" / "gkeep.conf"
shipped = root / "share" / "hypr" / "gkeep.conf"
if hypr_rule.exists() and shipped.exists() and hypr_rule.read_text() == shipped.read_text():
    hypr_rule.unlink()
    print(f"removed {hypr_rule}")
PY

if command -v hyprctl >/dev/null 2>&1; then
  hyprctl reload >/dev/null 2>&1 || true
fi
if command -v omarchy >/dev/null 2>&1; then
  omarchy restart waybar >/dev/null 2>&1 || true
fi

echo "Waybar pieces removed. Notes remain in ${XDG_DATA_HOME:-$HOME/.local/share}/gkeep/"
echo "Quattro: omarchy plugin remove io.github.veigapunk.gkeep"
