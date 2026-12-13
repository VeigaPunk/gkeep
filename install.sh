#!/bin/sh
# Install the gkeep waybar chip and floating window on this machine.
# Does not copy notes. Does not touch ~/.local/share/omarchy.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
mkdir -p "$HOME/.local/bin"
ln -sfn "$ROOT/bin/gkeep" "$HOME/.local/bin/gkeep"
chmod +x "$ROOT/bin/gkeep"

install_configs() {
  python3 - "$ROOT" <<'PY'
import shutil
import sys
from pathlib import Path

root = Path(sys.argv[1])
home = Path.home()
stamp_source = __import__("time").strftime("%s")

hypr_src = root / "share" / "hypr" / "gkeep.conf"
hypr_dst = home / ".config" / "hypr" / "gkeep.conf"
hypr_main = home / ".config" / "hypr" / "hyprland.conf"
hypr_dst.parent.mkdir(parents=True, exist_ok=True)
if not hypr_dst.exists() or hypr_dst.read_text() != hypr_src.read_text():
    shutil.copyfile(hypr_src, hypr_dst)

main_text = hypr_main.read_text()
if "hypr/gkeep.conf" not in main_text:
    backup = hypr_main.with_name(hypr_main.name + f".bak.{stamp_source}")
    shutil.copyfile(hypr_main, backup)
    if not main_text.endswith("\n"):
        main_text += "\n"
    main_text += "\n# gkeep local notes\nsource = ~/.config/hypr/gkeep.conf\n"
    hypr_main.write_text(main_text)
    print(f"backed up hyprland.conf to {backup.name}")

waybar = home / ".config" / "waybar" / "config.jsonc"
css = home / ".config" / "waybar" / "style.css"
text = waybar.read_text()
changed = False
if '"custom/gkeep"' not in text:
    old = '''  "modules-right": [
    "group/tray-expander",
    "custom/ai-usage",'''
    new = '''  "modules-right": [
    "group/tray-expander",
    "custom/gkeep",
    "custom/ai-usage",'''
    if old not in text:
        raise SystemExit("waybar modules-right does not match the expected tray layout")
    text = text.replace(old, new, 1)
    needle = '  "custom/ai-usage": {'
    block = '''  "custom/gkeep": {
    "exec": "~/.local/bin/gkeep waybar",
    "return-type": "json",
    "interval": 30,
    "signal": 12,
    "tooltip": true,
    "exec-on-event": false,
    "format": "{}",
    "on-click": "~/.local/bin/gkeep capture",
    "on-click-right": "~/.local/bin/gkeep list"
  },
  "custom/ai-usage": {'''
    if needle not in text:
        raise SystemExit("custom/ai-usage block missing from waybar config")
    text = text.replace(needle, block, 1)
    changed = True

if changed:
    backup = waybar.with_name(waybar.name + f".bak.{stamp_source}")
    shutil.copyfile(waybar, backup)
    waybar.write_text(text)
    print(f"backed up waybar config to {backup.name}")

shutil.copyfile(root / "share/waybar/gkeep.svg", css.with_name("gkeep.svg"))
style = css.read_text()
snippet = (root / "share" / "waybar" / "gkeep.css").read_text().strip() + "\n"
if "#custom-gkeep" not in style:
    backup = css.with_name(css.name + f".bak.{stamp_source}")
    shutil.copyfile(css, backup)
    css.write_text(style.rstrip() + "\n\n" + snippet)
    print(f"backed up waybar style to {backup.name}")
PY
}

install_configs

if command -v hyprctl >/dev/null 2>&1; then
  hyprctl reload >/dev/null
  hyprctl configerrors
fi

if command -v omarchy >/dev/null 2>&1; then
  omarchy restart waybar
fi

echo "gkeep installed. Notes stay in ${XDG_DATA_HOME:-$HOME/.local/share}/gkeep/"
