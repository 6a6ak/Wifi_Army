# Orange Pi WiFi / Tailscale Tool

A small interactive Bash helper for bringing up Wi‑Fi and managing Tailscale on an Orange Pi (Armbian) device.

**What it does**

- Check and list wireless interfaces
- Unblock and bring up a Wi‑Fi interface
- Scan for nearby Wi‑Fi SSIDs
- Connect to a Wi‑Fi network using NetworkManager (`nmcli`)
- Show IP, default route and perform a simple internet ping test
- Show Tailscale status and IP, and restart the Tailscale service
- Install required packages and enable services

**Usage**

1. Make the script executable:

```bash
chmod +x wifi-tool.sh
```

2. Run it on the target device (you will need sudo for some operations):

```bash
./wifi-tool.sh
```

3. Follow the interactive menu to choose actions.

**Default interface**
The script uses `wlp1s0` by default. To change it, edit the `IFACE` variable near the top of `wifi-tool.sh`.

**Menu actions**

- `1) Check WiFi interface` — Verifies the interface exists and runs `iw dev`.
- `2) Bring WiFi up` — Runs `rfkill unblock wifi`, sets regulatory domain to `SE` (Sweden), and brings the interface up.
- `3) Scan WiFi networks` — Uses `iw scan` and extracts `SSID:` lines.
- `4) Connect to WiFi` — Prompts for SSID and password and calls `nmcli`.
- `5) Show WiFi IP / route / internet test` — Shows `ip a`, default route, and pings `8.8.8.8`.
- `6) Check Tailscale` — Runs `tailscale status`, `tailscale ip -4`, and shows `tailscaled` systemd status.
- `7) Restart Tailscale` — Restarts the `tailscaled` systemd service and shows status.
- `8) Show laptop test commands` — Prints example `ping`, `ssh`, and `curl` commands using the device's Tailscale IP.
- `9) Install required packages` — Installs `network-manager`, `wireless-tools`, `iw`, `rfkill`, and `tailscale`, and enables `NetworkManager` and `tailscaled` services.

**Dependencies**

- `bash` (script is POSIX/bash compatible)
- `sudo` for privileged operations
- `ip`, `iw`, `rfkill`, `nmcli` (NetworkManager), `tailscale`, `systemctl`
- Debian/Ubuntu package manager (`apt`) for the `Install required packages` menu option

**Security / Notes**

- The script prompts interactively for Wi‑Fi passwords; it does not store them.
- `IFACE` is a plain variable — ensure it matches your device (use `iw dev` to list interfaces).
- Regulatory domain is set to `SE` in `bring_wifi_up()`; change if needed for your country.
- The `install_requirements` action uses `apt` and systemd — intended for Debian/Ubuntu-based Armbian.

**Example**
Run the script and choose `2` then `3` to bring the interface up and scan networks, or choose `9` to install packages.

**License and Attribution**
MIT-style: use, modify and share. No warranty provided.
