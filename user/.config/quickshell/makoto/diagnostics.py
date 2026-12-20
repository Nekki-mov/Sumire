#!/usr/bin/env python3

import argparse
import ipaddress
import json
import os
import re
import shutil
import subprocess
import time

from datetime import datetime
from pathlib import Path


def run(*args, partial=False):
    try:
        result = subprocess.run(
            args,
            stdin=subprocess.DEVNULL,
            capture_output=True,
            text=True,
            timeout=4,
            env={**os.environ, "LC_ALL": "C"},
        )
        if result.returncode == 0 or partial:
            return result.stdout.strip()
    except (OSError, subprocess.TimeoutExpired):
        pass
    return None


def read(path):
    try:
        return Path(path).read_text().strip()
    except OSError:
        return None


def card(title, value, detail, status="ok"):
    return {
        "title": title,
        "value": value,
        "detail": detail,
        "status": status,
    }


def security():
    boot = run("bootctl", "--no-pager", "status", partial=True) or ""

    secure = bool(re.search(r"Secure Boot:\s+enabled", boot))
    disabled = bool(re.search(r"Secure Boot:\s+disabled", boot))
    tpm = Path("/sys/class/tpm/tpm0").exists()

    source = run("findmnt", "-n", "-o", "SOURCE", "-M", "/")
    device = source.split("[", 1)[0] if source else ""
    crypt = run("lsblk", "-dn", "-o", "TYPE", device) if device else None

    details = [
        "Secure Boot: " + (
            "enabled" if secure else
            "disabled" if disabled else "unverified"
        ),
        "TPM2: " + ("detected" if tpm else "not detected"),
        "Root: " + ("encrypted mapping" if crypt == "crypt" else "unverified"),
        "TPM enrollment: not checked",
    ]

    return card(
        "Security",
        "Secure Boot enabled" if secure else "Review required",
        "\n".join(details),
        "ok" if secure and tpm and crypt == "crypt" else "warn",
    )


def dns_probe(server):
    result = run(
        "dig", "-r", "@" + server,
        "example.com", "A", "+short", "+time=2", "+tries=1"
    )

    for line in (result or "").splitlines():
        try:
            if ipaddress.ip_address(line).version == 4:
                return True
        except ValueError:
            continue

    return False


def network():
    active = run(
        "nmcli", "-t", "-f", "TYPE,DEVICE",
        "connection", "show", "--active"
    )

    vpn = active is not None and "wireguard:DangoNet" in active.splitlines()

    resolv = read("/etc/resolv.conf") or ""
    nameservers = re.findall(r"^nameserver\s+(\S+)", resolv, re.M)

    expected = ["10.0.0.199", "9.9.9.9", "149.112.112.112"]
    configured = nameservers == expected

    pihole = dns_probe(expected[0]) if vpn else None
    quad9 = dns_probe(expected[1])

    details = [
        "WireGuard: " + (
            "connected" if vpn else
            "disconnected" if active is not None else "unknown"
        ),
        "DNS order: " + ("correct" if configured else "review"),
        "Pi-hole: " + (
            "responding" if pihole is True else
            "no response" if pihole is False else "not tested"
        ),
        "Quad9: " + ("responding" if quad9 else "no response"),
    ]

    return card(
        "DangoNet",
        "Connected" if vpn else "Offline or unknown",
        "\n".join(details),
        "ok" if vpn and configured and pihole and quad9 else "warn",
    )


def optimus():
    try:
        data = json.loads(
            Path("/run/nvidia-idle-poweroff/status.json").read_text()
        )

        age = time.time() - float(data["updated_at"])
        if not 0 <= age < 20:
            raise ValueError("Stale telemetry")

        return card(
            "Optimus",
            str(data["power_state"]),
            "\n".join([
                "NVIDIA Quadro P1000",
                "Phase: " + str(data["phase"]),
                "Runtime: " + str(data["runtime_status"]),
                "Loaded modules: " + str(len(data["modules"])),
            ]),
        )

    except (OSError, ValueError, KeyError, TypeError):
        return card(
            "Optimus",
            "Unavailable",
            "Passive telemetry missing or outdated.",
            "unknown",
        )


def power():
    profile = run("powerprofilesctl", "get") or "unknown"
    devices = run("upower", "-e") or ""

    battery = next(
        (line for line in devices.splitlines() if "/battery_" in line),
        None,
    )

    info = run("upower", "-i", battery) if battery else None
    fields = {}

    for line in (info or "").splitlines():
        key, sep, value = line.strip().partition(":")
        if sep:
            fields[key] = value.strip()

    state = fields.get("state", "unknown")
    charging = state == "charging"

    details = [
        "Profile: " + profile,
        "State: " + state,
        ("Charge rate: " if charging else "Battery rate: ")
        + fields.get("energy-rate", "unknown"),
        ("Until full: " if charging else "Until empty: ")
        + fields.get(
            "time to full" if charging else "time to empty",
            "unknown",
        ),
    ]

    return card(
        "Power",
        fields.get("percentage", "Unavailable"),
        "\n".join(details),
        "ok" if info and profile != "unknown" else "unknown",
    )


def storage():
    usage = shutil.disk_usage("/")
    free = usage.free / 1024**3

    fs = run("findmnt", "-n", "-o", "FSTYPE", "-M", "/")
    snapshots = run("findmnt", "-n", "-o", "FSROOT", "-M", "/.snapshots")
    libvirt = run(
        "findmnt", "-n", "-o", "FSROOT",
        "-M", "/var/lib/libvirt/images"
    )

    return card(
        "Storage",
        f"{free:.1f} GiB free",
        "\n".join([
            "Filesystem: " + (fs or "unknown"),
            "Snapshot mount: " + ("present" if snapshots else "missing"),
            "VM storage: " + (
                "independent" if libvirt == "/@libvirt" else "review"
            ),
        ]),
        "ok" if fs == "btrfs" and snapshots and libvirt == "/@libvirt"
        else "warn",
    )


def virtualization():
    kvm = os.access("/dev/kvm", os.R_OK | os.W_OK)

    pool = run("virsh", "-r", "-c", "qemu:///system", "pool-info", "default")
    network = run("virsh", "-r", "-c", "qemu:///system", "net-info", "default")

    pool_ok = bool(re.search(r"^State:\s+running", pool or "", re.M))
    net_ok = bool(re.search(r"^Active:\s+yes", network or "", re.M))

    ready = kvm and pool_ok and net_ok

    return card(
        "Virtualization",
        "Ready" if ready else "Review required",
        "\n".join([
            "KVM: " + ("accessible" if kvm else "unavailable"),
            "Storage pool: " + ("running" if pool_ok else "unverified"),
            "NAT network: " + ("active" if net_ok else "unverified"),
            "Guest boot: not tested",
        ]),
        "ok" if ready else "warn",
    )


def services():
    counts = []

    for scope in ([], ["--user"]):
        result = run(
            "systemctl", *scope, "list-units",
            "--state=failed", "--no-legend", "--plain", "--no-pager"
        )

        counts.append(
            len(result.splitlines()) if result is not None else None
        )

    healthy = counts == [0, 0]

    return card(
        "System",
        "No failed units" if healthy else "Review required",
        f"System failures: {counts[0] if counts[0] is not None else 'unknown'}\n"
        f"Session failures: {counts[1] if counts[1] is not None else 'unknown'}",
        "ok" if healthy else "warn",
    )


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--export", action="store_true")
    args = parser.parse_args()

    report = {
        "schema": 1,
        "timestamp": datetime.now().astimezone().isoformat(),
        "cards": [
            security(),
            network(),
            optimus(),
            power(),
            storage(),
            virtualization(),
            services(),
        ],
    }

    if args.export:
        directory = Path.home() / ".local/state/sumire-makoto/reports"
        directory.mkdir(parents=True, mode=0o700, exist_ok=True)

        target = directory / (
            "diagnostics-" + datetime.now().strftime("%Y%m%d-%H%M%S-%f")
            + ".json"
        )

        fd = os.open(
            target,
            os.O_WRONLY | os.O_CREAT | os.O_EXCL,
            0o600,
        )

        with os.fdopen(fd, "w") as file:
            json.dump(report, file, indent=2)
            file.write("\n")

        report["export_path"] = str(target)

    print(json.dumps(report))


if __name__ == "__main__":
    main()
