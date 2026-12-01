#!/usr/bin/env python3
"""Recheck every Bend file when a .bend file changes."""

import os
import select
import shutil
import subprocess
import sys
import termios
import time
import tty
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


def snapshot():
    files = {}
    for folder, dirs, names in os.walk("."):
        dirs[:] = [name for name in dirs if name != ".git"]
        for name in names:
            if name.endswith(".bend"):
                path = Path(folder, name)
                try:
                    stat = path.stat()
                except FileNotFoundError:  # Editor replaced it mid-scan.
                    continue
                if path.is_file():
                    files[path] = (stat.st_ino, stat.st_mtime_ns, stat.st_size)
    return files


def show(errors=(), *, verified=False):
    terminal = sys.stdout.isatty() and os.environ.get("TERM") != "dumb"
    color = terminal and not os.environ.get("NO_COLOR")

    def tint(text, code):
        return f"\033[{code}m{text}\033[0m" if color else text

    if terminal:
        print("\033[2J\033[H", end="")
    if errors:
        print("\n\n".join(f"{tint(heading, 31)}\n{output}" for heading, output in errors),
              flush=True)
    else:
        status, shade = ("All verified", 32) if verified else ("No errors found", 92)
        print(tint(status, shade), flush=True)


def quit_requested(keyboard, timeout):
    if keyboard is None:
        time.sleep(timeout)
        return False
    ready, _, _ = select.select([keyboard], [], [], timeout)
    return bool(ready) and b"q" in os.read(keyboard, 1024)


def check(bend, files, keyboard, option):
    errors = []
    for path in sorted(files):
        if quit_requested(keyboard, 0):
            raise KeyboardInterrupt
        result = subprocess.run(
            [bend, f"./{path}", option],
            stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT, text=True, errors="replace",
        )
        if result.returncode:
            stage = " (verifier)" if option == "--verdict" else ""
            output = result.stdout.rstrip() or f"Exit code {result.returncode}"
            errors.append((f"{path}{stage}:", output))
    return errors


def watch(bend, keyboard):
    previous = None
    while True:
        files = snapshot()
        if files != previous:
            previous = files
            errors = check(bend, files, keyboard, "--check-only")
            show(errors)
            if not errors and files:
                errors = check(bend, files, keyboard, "--verdict")
                show(errors, verified=not errors)
        if quit_requested(keyboard, 0.25):
            return


def main():
    bend = shutil.which("bend")
    if not bend:
        sys.exit("watch-bend: bend not found on PATH (try nix develop)")
    os.chdir(ROOT)
    keyboard = sys.stdin.fileno() if sys.stdin.isatty() else None
    if keyboard is None:
        watch(bend, None)
        return
    settings = termios.tcgetattr(keyboard)
    try:
        tty.setcbreak(keyboard)  # Read q immediately; keep Ctrl+C as a signal.
        watch(bend, keyboard)
    finally:
        termios.tcsetattr(keyboard, termios.TCSADRAIN, settings)


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        pass
