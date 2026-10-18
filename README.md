# gkeep

Local post-it notes for an Omarchy waybar. Click the tray chip, paste a note, save it. **All notes** lists every note as `dd:mm [hh:mm]` plus a short summary. The open note shows that same stamp at the top right.

Notes are a JSON file in `$XDG_DATA_HOME/gkeep/` (usually `~/.local/share/gkeep/notes.json`). That directory is outside this repo. Do not commit it. The program does not sign in and does not call Google or any other network service.

The card is yellow, in the shape of an old Keep post-it. Opening `https://keep.google.com/` from a fresh browser only reached Google's sign-in page (REA evidence `ev_513733b43735a74e02545026c5e1a55a4e386bac0aa6e20243c1463cc541052c`), so the note chrome itself was not captured. The yellow card is this plugin's own post-it.

The note face is **JetBrainsMonoNL Nerd Font Mono**.

## Install

Dependencies: Python 3, `python-gobject`, and `gtk4`. The note window is a local GTK process. It does not sign in and it does not use the network.

Quattro bar:

```sh
omarchy plugin add https://github.com/VeigaPunk/gkeep.git --enable
```

Left click pastes a note. Right click opens the list.

Waybar. `./install.sh` changes your Waybar and Hyprland config only when you run it. It backs up both files, links `~/.local/bin/gkeep`, and inserts `custom/gkeep` on signal `12` when that id is free. It does not refresh Omarchy and it does not write under `~/.local/share/omarchy`.

```sh
git clone https://github.com/VeigaPunk/gkeep.git
cd gkeep
./install.sh
```

- Left click the chip: paste a note. **Paste**, **Save**, or Ctrl+Enter.
- **Copy** (top left) puts the whole note on the clipboard through `wl-copy`, so it is still there after the post-it closes.
- **All notes**, or right click the chip: the list.
- Click a row to open that note. **Delete** asks you to click **Confirm**.

## Remove

```sh
./uninstall.sh
omarchy plugin remove io.github.veigapunk.gkeep
```

`./uninstall.sh` removes the Waybar module, the window rule, and the launcher symlink. Notes in `$XDG_DATA_HOME/gkeep/` stay where they are.

## Plugin repo

This repository is the plugin. Keep personal notes out of it. Commits belong to the plugin, not to `notes.json`.
