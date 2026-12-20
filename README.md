# Proyecto Sumire

Personal workstation configuration for the Dell Precision 5530.

## Components

- Arch Linux / Ryoku / Hyprland
- Intel UHD 630 + NVIDIA Quadro P1000
- Custom on-demand NVIDIA Optimus
- Limine, Secure Boot and TPM2-backed LUKS2
- Oracle Kitty and custom Fastfetch
- Violet Noir / Dango browser customization
- AIR Plymouth theme
- WireGuard, WinApps and KVM/libvirt

## Repository layout

- `user/`: selected desktop configuration files.
- `system/`: selected system configuration files.
- `zen/`: browser appearance and start page assets.
- `assets/`: desktop personalization assets.

## Security

Never commit private keys, passwords, WireGuard profiles,
LUKS headers or complete browser profiles.

Boot configuration contains machine-specific settings.
Do not restore it blindly onto another computer.

Third-party artwork and internal service URLs must be
reviewed before publishing this repository.
