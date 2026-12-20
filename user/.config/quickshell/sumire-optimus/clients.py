#!/usr/bin/env python3

import json
import os
import re
from pathlib import Path

uid = os.getuid()
pci = Path("/sys/bus/pci/devices/0000:01:00.0")
devices = {
    "/dev/dri/" + entry.name
    for entry in (pci / "drm").glob("*")
    if re.fullmatch(r"(card|renderD)\d+", entry.name)
}

clients = []

for process in Path("/proc").iterdir():
    if not process.name.isdecimal():
        continue

    try:
        if process.stat().st_uid != uid:
            continue

        for fd in (process / "fd").iterdir():
            try:
                target = os.readlink(fd)
            except OSError:
                continue

            if (
                target in devices
                or re.fullmatch(
                    r"/dev/nvidia(?:\d+|ctl|-uvm|-uvm-tools|-modeset)",
                    target,
                )
            ):
                clients.append({
                    "pid": int(process.name),
                    "name": (process / "comm").read_text().strip(),
                })
                break

    except OSError:
        continue

print(json.dumps(sorted(clients, key=lambda x: x["pid"])))
