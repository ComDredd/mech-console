#!/usr/bin/env bash
# Mech Console installer - run from this folder in a normal terminal:
#   bash install.sh
# Safe to run again after changing config.json or updating the files.
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
PY="$(command -v python3 || true)"
[ -n "$PY" ] || { echo "Python 3 is required but was not found."; exit 1; }

echo "== 1/3  Settings"
if [ ! -f "$DIR/config.json" ]; then
  cp "$DIR/config.example.json" "$DIR/config.json"
  echo "   Created config.json - edit it to set your location, electricity rate and so on."
else
  echo "   Using your existing config.json"
fi

echo "== 2/3  HTML Wallpaper plugin for KDE Plasma"
DEST="$HOME/.local/share/plasma/wallpapers/de.unkn0wn.htmlwallpaper"
if [ -d "$DEST" ]; then
  echo "   Already installed (shared with LCARS Console) - leaving it as is"
else
  mkdir -p "$(dirname "$DEST")"
  cp -r "$DIR/plasma-plugin/htmlwallpaper" "$DEST"
  echo "   Installed to $DEST"
fi

echo "== 3/3  Starting the Mech Console helper (starts automatically at login)"
UNIT="$HOME/.config/systemd/user/mech-console.service"
mkdir -p "$(dirname "$UNIT")"
cat > "$UNIT" <<UNITEOF
[Unit]
Description=Mech Console live wallpaper helper
After=default.target

[Service]
ExecStart=$PY $DIR/server.py
Restart=on-failure
RestartSec=5

[Install]
WantedBy=default.target
UNITEOF
systemctl --user daemon-reload
systemctl --user enable mech-console.service >/dev/null
systemctl --user restart mech-console.service
sleep 2
PORT="$(grep -o '"port"[^0-9]*[0-9]*' "$DIR/config.json" | grep -o '[0-9]*$' || echo 8048)"
if curl -s "http://127.0.0.1:${PORT:-8048}/stats.json" | grep -q cpu; then
  echo "   Running: http://127.0.0.1:${PORT:-8048}"
else
  echo "   The helper didn't answer yet. Check: systemctl --user status mech-console"
fi

echo
echo "Last step - on the monitor you want it on:"
echo "  Right-click the desktop > Desktop and Wallpaper > Wallpaper type: HTML Wallpaper"
echo "  Set the page to  http://127.0.0.1:${PORT:-8048}  > Apply"
