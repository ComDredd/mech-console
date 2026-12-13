# Mech Console

A live **mech-cockpit HUD wallpaper** for KDE Plasma. A battle mech stands in a burning city
while red-and-black HUD panels show what your PC is doing in real time. The scene reacts to
your PC too: the mech's lights pulse with CPU load, the fire burns hotter as the GPU heats up,
and rain or snow falls when it's coming down outside.

A sister project to [LCARS Console](https://github.com/ComDredd/lcars-console). Both use the
same helper, so they can run side by side, one on each monitor.

It picks its layout from the screen shape:
- **16:9** (1920×1080 and up): the Harley mech on its own, HUD panels on both sides.
- **32:9 super-ultrawide** (5120×1440, 3840×1080): the full squad scene – mech, two pilots and a burning
  skyline – with all the HUD panels grouped on the right.

![Mech Console in motion](docs/demo.webp)

▶ [Full 30-second demo (MP4)](docs/demo.mp4)

![Mech Console on a 16:9 monitor](docs/screenshot.jpg)

### On a 32:9 super-ultrawide
![Mech Console on a 32:9 monitor in motion](docs/demo-ultrawide.webp)

![Mech Console on a 32:9 monitor](docs/screenshot-32x9.jpg)

## Features

| Panel | Shows |
|---|---|
| **Reactor** | CPU load (ring gauge), temperature, clock speed, memory in use, cores |
| **Armament** | GPU load, temperature, hotspot, VRAM and power draw |
| **Power Grid** | Estimated wall power, cost per hour, today and this month (kept across restarts), plus a 3-minute load graph |
| **Mission Clock** | Clock, date, uptime, network download/upload, combat status |
| **Environment** | Current weather and a 4-day forecast ([Open-Meteo](https://open-meteo.com/), free, no account) |
| **Ride Status** | GO / CAUTION / NO GO for riding (motorcycle, bicycle…), using your own temperature, wind and rain limits |
| **Munitions Bays** | Every drive, found automatically, and how full it is |
| **Hangar** | Pending system-image update (Fedora Atomic: Bazzite, Silverblue, Kinoite…), Flatpak updates, nearly full drives |
| **Active Mission** | The game you're playing (Steam, Proton, Lutris, Heroic…), session time and its electricity cost, or your last mission |
| **Status** | **Caution** for weather watches and advisories, **Warning** for weather warnings (US, National Weather Service) or an overheating CPU/GPU |
| **Night Watch** | Dims overnight; warnings still come through at full brightness |

### The scene is alive
- **Mech lights**: the eyes and chest light pulse faster and brighter as CPU load rises.
  On 32:9, the pilot's blue chest core breathes slowly too.
- **Fire and embers**: they flicker harder and throw more embers as the GPU gets hotter.
- **Weather**: rain or snow falls over the city when it's raining or snowing where you are.
- **Smoke** drifts across the skyline; a **red vignette** pulses during a Warning, and a striped
  **WARNING** banner appears if the CPU or GPU overheats.

![Warning state](docs/screenshot-warning.jpg)

### Light on resources
Effects are drawn from a few small sprites made once at startup, at no more than 30 frames a
second, and nothing is created per frame, so memory stays flat. Animation pauses when the
wallpaper is hidden, and the page reloads itself every 6 hours as a safety net.

## Requirements
- Linux with **systemd** and **Python 3.9+** (no extra Python packages)
- **KDE Plasma 6** to use it as a wallpaper (any browser works for just viewing it)
- **Qt WebEngine** for the wallpaper plugin (`rpm-ostree install qt6-qtwebengine` on Bazzite/Silverblue,
  `sudo dnf install qt6-qtwebengine` on Fedora, `sudo pacman -S qt6-webengine` on Arch,
  `sudo apt install qml6-module-qtwebengine` on Debian/Ubuntu)
- Sensors: AMD CPUs and GPUs report everything; Intel CPUs and NVIDIA GPUs (via `nvidia-smi`) work too
- **16:9** or **32:9** screens (it switches automatically)

## Install
```bash
git clone https://github.com/ComDredd/mech-console.git
cd mech-console
bash install.sh
```
The installer creates your `config.json`, installs the bundled HTML Wallpaper plugin (if
LCARS Console hasn't already) and starts the helper as a user service that runs at every login.

Then right-click the desktop on the monitor you want → **Desktop and Wallpaper** →
Wallpaper type **HTML Wallpaper** → URL `http://127.0.0.1:8048` → **Apply**.
(If HTML Wallpaper isn't listed yet, run `systemctl --user restart plasma-plasmashell` first.)

You can also just open <http://127.0.0.1:8048> in a browser.

## Settings
Edit `config.json`, then run `systemctl --user restart mech-console`.

| Setting | What it does |
|---|---|
| `port` | Default `8048` (LCARS Console uses `8047`) |
| `units` | `"imperial"` (°F, mph) or `"metric"` (°C, km/h) |
| `location` | `name`, `latitude`, `longitude` for weather |
| `weather_alerts` | US National Weather Service alerts (turns itself off outside the US) |
| `drives` | `"auto"`, or a list like `[{"label": "GAMES", "path": "/mnt/games"}]` |
| `electricity.rate_per_kwh` | Your all-in price per kWh (supply + delivery + taxes) |
| `electricity.monitors_w` | Add your monitors' watts if you want them counted |
| `electricity.*_w` | Tune the estimate for your hardware |
| `shuttlebay` | Ride Status limits: `no_go_below`, `caution_below` (temperature), `max_wind`, `max_gust`, `max_precip` (%), or `"enabled": false` |
| `night` | `start` and `end` hour (24-hour clock), `dim` (0.7 = 30% brightness), `enabled` |
| `red_alert` | CPU, GPU and GPU-hotspot temperatures (°C) that trigger a Warning |

If you already run LCARS Console, Mech Console picks up its electricity totals the first time it starts.

### About the power estimate
The GPU's own power sensor is used when available. CPU power is estimated from load, because
Linux only lets administrators read actual CPU power. The rest of the system is a fixed
`base_w`, divided by your power supply's efficiency.

## Try it without installing
Serve the `web` folder with any local web server (for example `python3 -m http.server` inside
`web/`) and add these to the address:

| Add | To see |
|---|---|
| `?sim=1` | Simulated readings |
| `&redalert=1` | Hardware warning drill |
| `&alert=yellow` / `&alert=red` | Weather caution / warning |
| `&wx=rain` / `&wx=snow` | Rain or snow over the scene |
| `&night=1` | Night dimming |
| `&game=0` | No game running (shows the last mission) |
| `&demo=1` | Hide the "simulation" note |

## Wallpapers included
Prefer a still picture? The `wallpapers/` folder has the artwork on its own:

| File | Size | For |
|---|---|---|
| `Mech-Squad-Ultrawide-5120x1440.jpg` | 5120×1440 | 32:9 super-ultrawide (49") monitors |
| `Harley-Mech-1920x1080.jpg` | 1920×1080 | 16:9 monitors |
| `Harley-Mech-Original-1216x832.png` | 1216×832 | The original render of the mech |
| `Pilot-Com.Dredd-832x1216.png` | 832×1216 | The pilot on his own (portrait) |

In KDE: right-click the desktop → **Desktop and Wallpaper** → Wallpaper type **Image** → **Add Image…**
→ Positioning **Scaled and Cropped**.

## Use your own art
Swap `web/img/bg.jpg` (16:9) or `web/img/bg-ultrawide.jpg` (32:9) for your own scene, and make the
matching `fire` picture the same image with everything except the fire blacked out. Then set where
the lights are in `ARTS` near the top of the script in `web/index.html` (eye, chest and other glow
coordinates, in pixels, and `gs` to scale the glow size).

## Uninstall
```bash
bash uninstall.sh
```
Removes the helper service. The HTML Wallpaper plugin is left in place because LCARS Console uses it too.

## Credits
Made by **Com.Dredd**. Artwork (scenes and wallpapers) is the author's own, made with ComfyUI.
Fonts, the wallpaper plugin and data services are listed in [THIRD_PARTY.md](THIRD_PARTY.md).

MIT License – © 2026 Com.Dredd
