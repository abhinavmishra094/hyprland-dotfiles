#!/usr/bin/env python3
"""Build a small JSON index of launchable XDG desktop entries."""

import configparser
import json
import os


def application_dirs():
    data_home = os.environ.get("XDG_DATA_HOME", os.path.expanduser("~/.local/share"))
    data_dirs = os.environ.get("XDG_DATA_DIRS", "/usr/local/share:/usr/share")
    return [os.path.join(path, "applications") for path in [data_home, *data_dirs.split(":")]]


def read_entry(path, desktop_id):
    parser = configparser.ConfigParser(interpolation=None, strict=False)
    try:
        parser.read(path, encoding="utf-8")
        entry = parser["Desktop Entry"]
    except (configparser.Error, KeyError, OSError, UnicodeError):
        return None

    if entry.get("Type") != "Application":
        return None
    if entry.getboolean("Hidden", fallback=False) or entry.getboolean("NoDisplay", fallback=False):
        return None

    name = entry.get("Name", "").strip()
    if not name:
        return None

    generic = entry.get("GenericName", "").strip()
    comment = entry.get("Comment", "").strip()
    keywords = " ".join((name, generic, entry.get("Keywords", ""))).lower()
    return {
        "id": desktop_id,
        "name": name,
        "subtitle": comment or generic or "Application",
        "keywords": keywords,
        "icon": entry.get("Icon", "").strip(),
    }


def main():
    applications = {}
    for directory in application_dirs():
        if not os.path.isdir(directory):
            continue
        try:
            names = os.listdir(directory)
        except OSError:
            continue
        for name in names:
            if not name.endswith(".desktop") or name in applications:
                continue
            application = read_entry(os.path.join(directory, name), name)
            if application:
                applications[name] = application

    print(json.dumps(sorted(applications.values(), key=lambda app: app["name"].lower())))


if __name__ == "__main__":
    main()
