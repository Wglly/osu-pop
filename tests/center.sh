#!/usr/bin/env bash
# Run with dbus-run-session -- bash tests/center.sh
set -euo pipefail
cd "$(dirname "$0")/.."
bin=$PWD/target/release/osu-pop
[[ -x $bin ]] || bin=$PWD/osu-pop
protocol=${WLR_POINTER_XML:-$(find /usr/share/wlr-protocols "${CARGO_HOME:-$HOME/.cargo}/registry/src" -name wlr-virtual-pointer-unstable-v1.xml -print -quit 2>/dev/null || true)}
test -f "$protocol" || { echo 'Set WLR_POINTER_XML to wlr-virtual-pointer-unstable-v1.xml'; exit 1; }
export XDG_RUNTIME_DIR
XDG_RUNTIME_DIR=$(mktemp -d)
export XDG_CONFIG_HOME=$XDG_RUNTIME_DIR/config HOME=$XDG_RUNTIME_DIR XDG_DATA_HOME=$XDG_RUNTIME_DIR/data
unset HYPRLAND_INSTANCE_SIGNATURE NIRI_SOCKET DISPLAY WAYLAND_DISPLAY SWAYSOCK
export XDG_CURRENT_DESKTOP=sway WLR_BACKENDS=headless WLR_RENDERER=pixman QT_QPA_PLATFORM=wayland LIBGL_ALWAYS_SOFTWARE=1 QSG_RHI_BACKEND=opengl
export HTTPS_PROXY=http://127.0.0.1:1 https_proxy=http://127.0.0.1:1
echo "Test output $HOME"
wayland-scanner client-header "$protocol" "$HOME/pointer.h"
wayland-scanner private-code "$protocol" "$HOME/pointer.c"
cc -I"$HOME" tests/pointer.c "$HOME/pointer.c" -lwayland-client -o "$HOME/pointer"
mkdir -p "$XDG_DATA_HOME/applications"
printf '[Desktop Entry]\nType=Application\nName=PopExample\nExec=/usr/bin/touch %s/launched\n' "$HOME" > "$XDG_DATA_HOME/applications/pop-example.desktop"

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
for bin_name in nmcli bluetoothctl; do
    printf '#!/bin/sh\nexit 0\n' > "$HOME/bin/$bin_name"
    chmod +x "$HOME/bin/$bin_name"
done
echo paused > "$HOME/mode"
config="$XDG_CONFIG_HOME/osu-pop-rust/config.json"
printf '%s' '{"sliderTracks":"[{\"apps\":\"pop-example\"}]","userName":"Player","vinylMode":2,"vinylTint":true,"centerAlbumArt":true,"backgroundRotation":false,"uiSounds":false}' > "$config"
python tests/mock_player.py > "$HOME/mock.log" 2>&1 &
mock=$!
"$bin" > "$HOME/qs.log" 2>&1 &
shell_pid=$!
trap 'kill "$mock" "$shell_pid" "$wm" 2>/dev/null || true' EXIT
sleep 4
export SWAYSOCK
SWAYSOCK=$(find "$HOME" -name 'sway-ipc*.sock'|head -1)
coproc POINTER { "$HOME/pointer"; }
cursor() { echo "$*" >&"${POINTER[1]}"; sleep .09; }
press() { cursor press button1; }
release() { cursor release button1; }
cursor set 720 466
press
sleep .5
cursor set 720 230
cursor set 720 466
release
sleep .4
test ! -e "$HOME/launched"
press
sleep .55
cursor set 719 449
cursor set 720 230
sleep .4
grim "$HOME/slider.png"
release
cursor set 310 280
sleep .5
"$bin" ipc initial
echo playing > "$HOME/mode"
sleep 2
grim "$HOME/vinyl.png"
cursor set 943 466
press
cursor set 720 689
release
cursor set 310 280
sleep .3
test -f "$HOME/launched"
cp "$HOME/seek" "$HOME/scrub"
cursor set 943 466
cursor press button3
cursor release button3
cursor set 720 689
cursor press button3
cursor release button3
sleep .35
grim "$HOME/loop.png"
cp "$HOME/seek" "$HOME/loop"
cursor press button3
cursor release button3
cursor set 720 466
press; release; press; release
sleep .5
"$bin" ipc centerBarSettings
sleep 1
grim "$HOME/controls.png"
"$bin" ipc closeOverlay
python tests/dragsource.py > "$HOME/drag.log" 2>&1 &
source_pid=$!
sleep 1
swaymsg -q '[title="DragFixture"] floating enable, move position 50 300'
cursor set 110 420
press
cursor set 140 420
cursor set 155 420
cursor set 161 420
cursor set 340 420
cursor set 720 450
sleep .6
cursor set 719 449
cursor set 720 230
sleep .6
grim "$HOME/drop.png"
release
cursor set 310 280
sleep .7
grim "$HOME/result.png"
test -f "$HOME/toggle"
grep -q 'dropWallpaper.*bg-sakura.jpg' "$config"
# Open the overlay during a real drag, drop on the hub and click Copy path.
cursor set 110 420
press
cursor set 140 420
cursor set 155 420
"$bin" ipc dropCircle
sleep .5
cursor set 340 420
cursor set 720 450
sleep .5
release
sleep .3
cursor set 720 670
sleep .35
grim "$HOME/choose.png"
press
release
sleep .4
test "$(wl-paste -n)" = "$PWD/assets/images/bg-sakura.jpg"
kill "$source_pid" || true
sed -i 's/"uiTheme": "osu"/"uiTheme": "in-falsus"/;s/"language": "zh_CN"/"language": "en_US"/' "$config"
sleep .8
grim "$HOME/alternate.png"
"$bin" ipc centerBarSettings
sleep .9
grim "$HOME/english-controls.png"
"$bin" stop
if grep -E 'TypeError|ReferenceError|Binding loop|ERROR scene|WARN scene' "$HOME/qs.log"; then exit 1; fi
python - "$HOME" <<'PY'
from pathlib import Path
import sys
home = Path(sys.argv[1])
assert abs(int((home/"scrub").read_text()) - 120000000) < 1000000
assert abs(int((home/"loop").read_text()) - 60000000) < 1000000
PY
echo 'Center gestures passed'
