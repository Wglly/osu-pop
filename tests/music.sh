#!/usr/bin/env bash
# Run with dbus-run-session -- bash tests/music.sh
set -euo pipefail
cd "$(dirname "$0")/.."
bin=$PWD/target/release/osu-pop
[[ -x $bin ]] || bin=$PWD/osu-pop
export XDG_RUNTIME_DIR
XDG_RUNTIME_DIR=$(mktemp -d)
export XDG_CONFIG_HOME=$XDG_RUNTIME_DIR/config HOME=$XDG_RUNTIME_DIR XDG_DATA_HOME=$XDG_RUNTIME_DIR/data
unset HYPRLAND_INSTANCE_SIGNATURE NIRI_SOCKET DISPLAY WAYLAND_DISPLAY SWAYSOCK
export XDG_CURRENT_DESKTOP=sway WLR_BACKENDS=headless WLR_RENDERER=pixman QT_QPA_PLATFORM=wayland LIBGL_ALWAYS_SOFTWARE=1 QSG_RHI_BACKEND=opengl
export HTTPS_PROXY=http://127.0.0.1:1 https_proxy=http://127.0.0.1:1
echo "Test output $HOME"
printf "output * mode 1440x900\nxwayland disable\n" > "$HOME/sway.conf"
sway -c "$HOME/sway.conf" > "$HOME/sway.log" 2>&1 &
wm=$!
trap 'kill "$wm" 2>/dev/null || true' EXIT
sleep .6
export WAYLAND_DISPLAY=wayland-1
mkdir -p "$HOME/bin" "$XDG_CONFIG_HOME/osu-pop-rust"
cat > "$HOME/bin/cava" <<'STUB'
#!/usr/bin/env python3
from pathlib import Path
import time
while True:
    mode = (Path.home() / "mode").read_text().strip()
    values = [77,65,58,43,20,13,38,61,57,38,33,49,32,14,9,16]
    if mode == "quiet": values = [v//4 for v in values]
    if mode == "silent": values = [0]*16
    print(";".join(map(str,values))+";", flush=True)
    time.sleep(1/60)
STUB
chmod +x "$HOME/bin/cava"
export PATH="$HOME/bin:$PATH"
echo paused > "$HOME/mode"
config="$XDG_CONFIG_HOME/osu-pop-rust/config.json"
printf '{"centerAlbumArt":true,"backgroundRotation":false,"uiSounds":false}' > "$config"
python tests/mock_player.py > "$HOME/mock.log" 2>&1 &
mock=$!
"$bin" > "$HOME/qs.log" 2>&1 &
shell_pid=$!
trap 'kill "$mock" "$shell_pid" "$wm" 2>/dev/null || true' EXIT
sleep 4
grim "$HOME/initial.png"
"$bin" ipc showMenu
sleep 1
grim "$HOME/showMenu.png"
"$bin" ipc initial
sleep 1
for mode in paused playing quiet silent missing paused; do
    echo "$mode" > "$HOME/mode"
    sleep .8
    grim "$HOME/$mode.png"
done
echo playing > "$HOME/mode"
sleep .7
sed -i 's/"centerAlbumArt": true/"centerAlbumArt": false/' "$config"
sleep .8
grim "$HOME/logo.png"
"$bin" ipc centerBarSettings
sleep 1
grim "$HOME/options.png"
"$bin" ipc closeOverlay
sed -i 's/"centerAlbumArt": false/"centerAlbumArt": true/;s/"audioVisualizer": true/"audioVisualizer": false/' "$config"
sleep 1
grim "$HOME/no-spectrum.png"
sed -i 's/"uiTheme": "osu"/"uiTheme": "in-falsus"/;s/"audioVisualizer": false/"audioVisualizer": true/' "$config"
sleep 1
grim "$HOME/falsus.png"
echo paused > "$HOME/mode"
sleep 1
grim "$HOME/falsus-paused.png"
"$bin" stop
if grep -E 'TypeError|ReferenceError|Binding loop|ERROR scene|WARN scene' "$HOME/qs.log"; then exit 1; fi
