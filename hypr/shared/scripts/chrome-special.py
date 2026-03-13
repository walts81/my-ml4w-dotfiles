#!/usr/bin/env python3

import json
import subprocess
import sys
from pathlib import Path
import re
import time


def profile_sort_key(item: tuple[str, str]) -> tuple[int, int, str]:
    name, directory = item
    if directory == "Default":
        return (0, 0, "")

    match = re.fullmatch(r"Profile (\d+)", directory)
    if match:
        return (1, int(match.group(1)), "")

    return (2, 0, name.lower())


def has_special_browser_window() -> bool:
    clients = get_clients()
    for client in clients:
        workspace = (client.get("workspace") or {}).get("name")
        cls = client.get("class")
        if workspace == "special:browser" and cls == "google-chrome":
            return True
    return False


def get_clients() -> list[dict]:
    try:
        clients = json.loads(subprocess.check_output(["hyprctl", "-j", "clients"], text=True))
    except Exception:
        return []
    return clients


def choose_profile() -> str | None:
    local_state = Path.home() / ".config/google-chrome/Local State"
    default_profile = "Default"

    try:
        data = json.loads(local_state.read_text())
    except Exception:
        return default_profile

    info_cache = ((data.get("profile") or {}).get("info_cache") or {})
    options = []
    for directory, meta in info_cache.items():
        name = (meta or {}).get("name") or directory
        options.append((name, directory))

    chrome_dir = Path.home() / ".config/google-chrome"
    for path in chrome_dir.iterdir():
        if not path.is_dir():
            continue
        if path.name == "Default" or re.fullmatch(r"Profile \d+", path.name):
            if not any(directory == path.name for _, directory in options):
                options.append((path.name, path.name))

    if not options:
        options.append(("Default", default_profile))

    options.sort(key=profile_sort_key)

    menu_input = "\n".join(f"{name}\t{directory}" for name, directory in options)
    try:
        result = subprocess.run(
            ["rofi", "-dmenu", "-i", "-p", "Chrome profile"],
            input=menu_input,
            text=True,
            capture_output=True,
            check=False,
        )
    except FileNotFoundError:
        return default_profile

    selection = result.stdout.strip()
    if not selection:
        return None

    if "\t" in selection:
        return selection.rsplit("\t", 1)[1]

    for name, directory in options:
        if selection == name or selection == directory:
            return directory

    return default_profile


def launch_special_browser(profile_directory: str) -> None:
    before = {
        client.get("address")
        for client in get_clients()
        if client.get("class") == "google-chrome" and client.get("address")
    }

    command = f'google-chrome-stable --profile-directory="{profile_directory}" --new-window'
    subprocess.run(["hyprctl", "dispatch", "exec", command], check=False)

    for _ in range(60):
        time.sleep(0.1)
        clients = get_clients()
        for client in clients:
            if client.get("class") != "google-chrome":
                continue
            address = client.get("address")
            if not address or address in before:
                continue
            subprocess.run(
                [
                    "hyprctl",
                    "dispatch",
                    "movetoworkspacesilent",
                    f"special:browser,address:{address}",
                ],
                check=False,
            )
            return


def main() -> int:
    if has_special_browser_window():
        return 0

    profile_directory = choose_profile()
    if profile_directory is None:
        return 0

    launch_special_browser(profile_directory)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
