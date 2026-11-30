#!/usr/bin/env python3
"""Dresses Firefox in the desktop theme's browser theme (both from
addons.mozilla.org, installed in the profile):

    hyrule      Pixel Zelda Ocarina [Animated]
    hallownest  Pixel Hollow Knight [Animated]

    firefox-theme.py        match ~/.local/state/desktop-theme

Firefox has no way to switch themes from outside while it runs, and writes its
add-on state back when it quits, so with Firefox open this waits for it to
close and switches then: the next window opens in the new theme. Run detached
by theme-apply.sh, and at login (hypr/autostart.lua).
"""

import configparser
import fcntl
import json
import os
import pathlib
import re
import select
import shutil
import sys

THEMES = {
    "hyrule": "{eda96dc9-2b31-4acd-93a1-da91ec49c7e3}",      # Pixel Zelda Ocarina [Animated]
    "hallownest": "{7be8469f-05ce-4004-aae9-a4162475488c}",  # Pixel Hollow Knight [Animated]
}

HOME = pathlib.Path.home()
CONFIG = pathlib.Path(os.environ.get("XDG_CONFIG_HOME") or HOME / ".config")
STATE = pathlib.Path(os.environ.get("XDG_STATE_HOME") or HOME / ".local/state") / "desktop-theme"
RUNTIME = pathlib.Path(os.environ.get("XDG_RUNTIME_DIR") or "/tmp")


def wanted() -> str | None:
    try:
        return THEMES.get(STATE.read_text().strip())
    except OSError:
        return None


def profile() -> pathlib.Path | None:
    """The profile Firefox opens by default: its install's, else the marked one."""
    for root in (CONFIG / "mozilla/firefox", HOME / ".mozilla/firefox"):
        ini = configparser.RawConfigParser(strict=False)
        ini.read([root / "installs.ini", root / "profiles.ini"])
        found = []
        for section in ini.sections():
            s = ini[section]
            if not section.startswith("Profile"):
                if "Default" in s:
                    found.insert(0, root / s["Default"])
            elif s.get("Default") == "1" and "Path" in s:
                found.append(root / s["Path"] if s.get("IsRelative", "1") == "1" else pathlib.Path(s["Path"]))
        for p in found:
            if (p / "extensions.json").exists():
                return p
    return None


def active(prof: pathlib.Path) -> str | None:
    db = json.loads((prof / "extensions.json").read_text())
    return next((a["id"] for a in db["addons"] if a.get("type") == "theme" and a.get("active")), None)


def holder(prof: pathlib.Path) -> int | None:
    """The Firefox process that has the profile open, if one does."""
    try:
        pid = int(os.readlink(prof / "lock").rsplit("+", 1)[1])
        if pathlib.Path(f"/proc/{pid}/comm").read_text().startswith("firefox"):
            return pid
    except (OSError, ValueError, IndexError):
        pass
    return None


def switch(prof: pathlib.Path, theme: str) -> None:
    db_path = prof / "extensions.json"
    db = json.loads(db_path.read_text())
    themes = [a for a in db["addons"] if a.get("type") == "theme"]
    if not any(a["id"] == theme for a in themes):
        print(f"firefox-theme: {theme} isn't installed in {prof}", file=sys.stderr)
        return
    for a in themes:
        a["active"] = a["id"] == theme
        a["userDisabled"] = not a["active"]
    tmp = db_path.with_suffix(".json.tmp")
    tmp.write_text(json.dumps(db))
    shutil.copymode(db_path, tmp)
    os.replace(tmp, db_path)

    prefs_path = prof / "prefs.js"
    prefs = prefs_path.read_text()
    line = f'user_pref("extensions.activeThemeID", "{theme}");'
    prefs, n = re.subn(r'user_pref\("extensions\.activeThemeID", "[^"]*"\);', lambda _: line, prefs)
    prefs_path.write_text(prefs if n else prefs.rstrip("\n") + "\n" + line + "\n")

    # The add-on startup cache still has the old theme enabled; Firefox
    # rebuilds it from extensions.json on its next start
    (prof / "addonStartup.json.lz4").unlink(missing_ok=True)


def main() -> None:
    prof = profile()
    if prof is None:
        return
    # One of us at a time: a second run leaves the change to the one already
    # waiting, which reads the theme only once Firefox is closed
    lock = open(RUNTIME / "firefox-theme.lock", "w")
    try:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError:
        return

    applied = None
    while (theme := wanted()) and theme != applied:
        if active(prof) == theme:
            applied = theme
            continue
        if (pid := holder(prof)) is not None:
            try:
                fd = os.pidfd_open(pid)
            except ProcessLookupError:
                continue
            select.select([fd], [], [])
            os.close(fd)
            continue  # it may have restarted itself
        switch(prof, theme)
        applied = theme


if __name__ == "__main__":
    main()
