# Sumire recovery

## Hardware

- Dell Precision 5530
- Intel Core i7-8850H
- Intel UHD Graphics 630
- NVIDIA Quadro P1000
- 48 GiB RAM

## Storage and boot

- UEFI / Limine
- Btrfs / Snapper
- LUKS2 with TPM2-backed unlocking
- Secure Boot with locally managed keys
- Signed UKI and PCR11 policy
- Signed EFI fallback with synchronization hooks

## Reconstruction order

1. Install Arch Linux and Ryoku.
2. Review and reinstall the required packages.
3. Restore desktop customizations.
4. Configure NVIDIA on-demand power management.
5. Configure Limine and the initramfs.
6. Generate or securely recover signing keys.
7. Configure Secure Boot and TPM2 enrollment.
8. Verify UKI signatures and EFI fallback.
9. Restore Plymouth and browser customization.
10. Configure WireGuard and WinApps credentials.
11. Configure KVM/libvirt.
12. Test reboot, suspend and GPU power management.

## Ryoku persistence

Keep these files outside the user_edits overlay:

- ~/.config/hypr/user.lua
- ~/.config/kitty/user.conf

Use the overlay only for intentional full-file overrides.
GUI-generated settings should be managed through Ryoku Settings.

## Important

This repository is a configuration reference, not an installer.

Never blindly restore machine-specific boot parameters,
partition identifiers or TPM policies.

Private signing keys, LUKS headers, passwords and VPN
credentials must be backed up separately and securely.

Keep the LUKS recovery passphrase available.

Hibernation is not part of Sumire's requirements.

## Personalization assets

### Zen

Restore the CSS files into the new browser profile.
Review zen/user.js and adapt local paths to the account.

Install zen/start-page/index.html at:
~/.local/share/violet/dango/index.html

Configure New Tab Override to use the local Dango page.

### Limine

docs/limine-theme.conf contains the visual configuration.
assets/air-background.png is the corresponding wallpaper.

After applying the theme, regenerate the required hashes,
enroll the configuration, verify signatures and synchronize
the EFI fallback using the established boot procedure.

### Ryoku reload cover

Select the image referenced in docs/reload-cover.json
through Ryoku Settings.

### Packages

The package lists describe the original installation.
They are an inventory, not an automatic installation script.
