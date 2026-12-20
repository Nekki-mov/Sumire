# DangoNet integration

## WireGuard

- Managed by NetworkManager.
- Connection name: DangoNet.
- Autoconnect: enabled.
- Default Internet route: local network.
- Private network routes: WireGuard.

## DNS

1. Pi-hole: 10.0.0.199
2. Quad9: 9.9.9.9
3. Quad9: 149.112.112.112

Global DNS configuration managed by NetworkManager.

VPN outage, public DNS fallback and internal DNS
recovery have been tested successfully.

Automatic activation after a reboot remains untested.

Never commit WireGuard private keys or connection files.
