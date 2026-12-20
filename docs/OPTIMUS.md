# Sumire Optimus 2.0

- Intel UHD Graphics 630 is the default desktop GPU.
- NVIDIA Quadro P1000 is activated on demand.
- Shared leases protect applications launched through nvidia-run.
- Automatic power off after 60 seconds of inactivity.
- Passive JSON telemetry in /run/nvidia-idle-poweroff/status.json.
- Desktop widget implemented with Wayland Layer Shell.
- Independent Quickshell control panel with NVIDIA app launchers.
- Current-user GPU device client detection through /proc.

No polling through nvidia-smi.
No modifications to the Valentines bundle.

## Session integration

The widget service is enabled with:

    systemctl --user enable --now sumire-optimus-widget.service

The persistent floating window rule lives in Hyprland user.lua.

## Recovery

Review the existing restricted sudo authorization for nvidia-wake.
Do not grant unrestricted passwordless sudo.

Review hardware-specific PCI addresses before restoring.
Enable the root NVIDIA power management service after installation.

Confirm GPU activation and return to D3cold.
Revalidate session startup after reboot.

## Desktop layer ordering

Optimus remains on the Wayland bottom layer.

The systemd drop-in propagates Ryoku shell restarts to the
Optimus widget. An ExecStartPre helper waits for the
ryoku-widgets layer before starting Quickshell.

The wait is bounded to 12 seconds.
No additional persistent monitoring process is required.

Validated after restarting ryoku-shell.service.
Cold boot validation remains pending.

## OpenGL validation — 2026-12-20

- Default renderer: Intel UHD Graphics 630.
- On-demand renderer: NVIDIA Quadro P1000.
- OpenGL 4.6 via GLX/XWayland.
- Sustained rendering: 20 seconds at approximately 60 FPS.
- Automatic module unloading and D3cold after 60 seconds.
- Native Wayland/EGL remains untested.
