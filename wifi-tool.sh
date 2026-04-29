#!/usr/bin/env bash

set -euo pipefail

IFACE="wlp1s0"

pause() {
  echo
  read -rp "Press Enter to continue..."
}

show_header() {
  clear
  echo "Orange Pi WiFi / Tailscale Tool"
  echo "Interface: $IFACE"
  echo "--------------------------------"
}

check_interface() {
  echo "Checking WiFi interface..."
  ip link show "$IFACE" || {
    echo "ERROR: Interface $IFACE not found."
    echo "Run: iw dev"
    pause
    return
  }

  echo
  iw dev
  pause
}

bring_wifi_up() {
  echo "Unblocking WiFi..."
  sudo rfkill unblock wifi || true

  echo "Setting regulatory domain to Sweden..."
  sudo iw reg set SE || true

  echo "Bringing interface up..."
  sudo ip link set "$IFACE" up

  echo "Done."
  pause
}

scan_wifi() {
  echo "Scanning WiFi networks..."
  sudo iw dev "$IFACE" scan | grep "SSID:" | sed 's/^[ \t]*//'
  pause
}

connect_wifi() {
  read -rp "SSID: " SSID
  read -rsp "Password: " PASSWORD
  echo

  echo "Connecting to WiFi..."
  sudo nmcli dev wifi connect "$SSID" password "$PASSWORD" ifname "$IFACE"

  echo "Connected."
  pause
}

show_ip_status() {
  echo "IP addresses:"
  ip a show "$IFACE"

  echo
  echo "Default route:"
  ip route | grep default || true

  echo
  echo "Internet test:"
  ping -c 3 8.8.8.8 || true

  pause
}

check_tailscale() {
  echo "Tailscale status:"
  tailscale status || true

  echo
  echo "Tailscale IP:"
  tailscale ip -4 || true

  echo
  echo "Tailscale service:"
  systemctl status tailscaled --no-pager || true

  pause
}

restart_tailscale() {
  echo "Restarting Tailscale..."
  sudo systemctl restart tailscaled

  sleep 3

  echo
  tailscale status || true
  tailscale ip -4 || true

  pause
}

test_from_laptop_hint() {
  TAILSCALE_IP="$(tailscale ip -4 2>/dev/null || true)"

  echo "Use these from your laptop:"
  echo
  echo "ping $TAILSCALE_IP"
  echo "ssh telemetry@$TAILSCALE_IP"
  echo "curl http://$TAILSCALE_IP:9464/metrics"
  echo "curl http://$TAILSCALE_IP:2112/metrics"
  echo "curl http://$TAILSCALE_IP:8222/healthz"
  echo
  echo "If you use hostname, prefer:"
  hostname
  echo

  pause
}

install_requirements() {
  echo "Installing requirements..."
  sudo apt update
  sudo apt install -y network-manager wireless-tools iw rfkill tailscale

  sudo systemctl enable NetworkManager
  sudo systemctl start NetworkManager

  sudo systemctl enable tailscaled
  sudo systemctl start tailscaled

  echo "Done."
  pause
}

while true; do
  show_header

  echo "1) Check WiFi interface"
  echo "2) Bring WiFi up"
  echo "3) Scan WiFi networks"
  echo "4) Connect to WiFi"
  echo "5) Show WiFi IP / route / internet test"
  echo "6) Check Tailscale"
  echo "7) Restart Tailscale"
  echo "8) Show laptop test commands"
  echo "9) Install required packages"
  echo "0) Exit"
  echo

  read -rp "Choose option: " choice

  case "$choice" in 1) check_interface ;; 2) bring_wifi_up ;; 3) scan_wifi ;; 4) connect_wifi ;; 5) show_ip_status ;; 6) check_tailscale ;; 7) restart_tailscale ;; 8) test_from_laptop_hint ;; 9) install_requirements ;; 0) exit 0 ;;
  *) echo "Invalid option"; pause ;;
  esac
done
