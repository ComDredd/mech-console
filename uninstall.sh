#!/usr/bin/env bash
# Removes the Mech Console helper service. The HTML Wallpaper plugin is left alone
# because LCARS Console uses it too. Your config.json and these files stay.
systemctl --user disable --now mech-console.service 2>/dev/null || true
rm -f "$HOME/.config/systemd/user/mech-console.service"
systemctl --user daemon-reload
echo "Mech Console helper removed. Pick another wallpaper (or LCARS Console) in Desktop and Wallpaper."
echo "(Electricity totals are kept in ~/.local/state/mech-console/ - delete that folder too if you like.)"
