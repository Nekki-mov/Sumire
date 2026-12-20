# Quickshell maintenance

## Local rebuild — 2026-12-20

The official Quickshell 0.3.2-1 package was compiled against
Qt 6.12.0, while Sumire had upgraded to Qt 6.12.1.

Quickshell was rebuilt locally using the official Arch Linux
packaging source.

- Repository: https://gitlab.archlinux.org/archlinux/packaging/packages/quickshell.git
- Tag: 0.3.2-1
- Commit: 341378af3c7a59abd642842b61a2831f89220ae9
- Local package release: 0.3.2-1.1
- Qt base: 6.12.1-2
- Additional build dependencies: cli11, vulkan-headers

Only pkgrel was changed in the official PKGBUILD.

## Recovery

Build artifacts and the original package are preserved under:

    ~/.local/state/sumire/quickshell-builds/

Snapper recovery snapshot: 48.
Package transaction snapshots: 49 and 50.

## Validation

- Quickshell smoke test passed.
- Qt build mismatch warning disappeared.
- Ryoku shell and Optimus widget active.
- NVIDIA remains in D3cold.

## Future updates

Review Quickshell compatibility after Qt upgrades.
Prefer a compatible official package when available.
Do not permanently pin Qt or Quickshell versions.
