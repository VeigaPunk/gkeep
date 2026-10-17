"""One-line JSON for a waybar custom module. Local count only."""

from __future__ import annotations

import json

from gkeep.notes import format_stamp, list_notes, parse_created, summary

ICON = "\uf249"


def payload() -> dict:
    notes = list_notes()
    count = len(notes)
    text = f"{ICON} {count}"
    if count == 0:
        tip = "Local notes\nClick to paste a note"
        kind = "empty"
    else:
        latest = notes[0]
        tip = (
            f"{count} local notes\n"
            f"{format_stamp(parse_created(latest))}  {summary(latest.get('body', ''), 60)}\n"
            "Click to paste · right-click for the list"
        )
        kind = "notes"
    return {"text": text, "tooltip": tip, "class": kind}


def render() -> str:
    return json.dumps(payload(), ensure_ascii=False)
