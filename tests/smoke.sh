#!/usr/bin/env bash
# Run with dbus-run-session -- bash tests/smoke.sh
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
# Use fixture names in screenshots, never the tester's nearby devices.
mkdir -p "$HOME/bin" "$XDG_CONFIG_HOME/osu-pop-rust"
export PATH="$HOME/bin:$PATH"
cat > "$HOME/bin/nmcli" <<'STUB'
#!/usr/bin/env bash
case "$*" in
    *"radio wifi") echo enabled ;;
    *"wifi list"*) printf 'yes:91:WPA2:Rhythm Studio\nno:68:WPA3:Studio 5G\nno:54:--:Guest\n' ;;
    *"connection show"*) echo '802-11-wireless:Rhythm Studio' ;;
esac
STUB
cat > "$HOME/bin/bluetoothctl" <<'STUB'
#!/usr/bin/env bash
if [[ $1 == show ]]; then printf 'Powered: yes\nDiscovering: no\n'; fi
STUB
chmod +x "$HOME/bin/"{nmcli,bluetoothctl}
config="$XDG_CONFIG_HOME/osu-pop-rust/config.json"
printf '{"userName":"Player","backgroundRotation":false,"uiSounds":false}' > "$config"
mkdir -p "$XDG_DATA_HOME/applications"
printf '[Desktop Entry]\nType=Application\nName=PopExample\nKeywords=星轨;\nExec=/usr/bin/touch %s/launched\n' "$HOME" > "$XDG_DATA_HOME/applications/pop-example.desktop"
printf "output * mode 1440x900\nxwayland disable\n" > "$HOME/sway.conf"
sway -c "$HOME/sway.conf" > "$HOME/sway.log" 2>&1 &
wm=$!
trap 'kill "$wm" 2>/dev/null || true' EXIT
sleep .6
export WAYLAND_DISPLAY=wayland-1
export SWAYSOCK
SWAYSOCK=$(find "$HOME" -name 'sway-ipc*.sock'|head -1)
"$bin" > "$HOME/qs.log" 2>&1 &
shell_pid=$!
trap 'kill "$shell_pid" "$wm" 2>/dev/null || true' EXIT
sleep 4
for i in initial showMenu settings quick wifi bluetooth resources weather media calendar notifications topbarSettings centerBarSettings launcher dashboard closeDashboard hideMenu; do
    "$bin" ipc "$i"
    sleep 0.95
    grim "$HOME/$i.png"
    if [[ $i == launcher ]]; then
        wtype -s 400 -d 35 'popexample' -s 1300 -k Return &
        keyboard=$!
        sleep 1.4
        grim "$HOME/search.png"
        wait "$keyboard"
        sleep .4
        grim "$HOME/after-enter.png"
        test -f "$HOME/launched"
    fi
done
swaymsg output HEADLESS-1 mode 1024x720
"$bin" ipc showMenu
sleep 1
grim "$HOME/small.png"
"$bin" ipc appearanceSettings
sleep 1
grim "$HOME/small-settings.png"
"$bin" ipc quick
sleep 1
grim "$HOME/small-quick.png"
"$bin" ipc dashboard
sleep 1
grim "$HOME/compact.png"
"$bin" ipc closeDashboard
sed -i 's/"uiTheme": "osu"/"uiTheme": "in-falsus"/;s/"language": "zh_CN"/"language": "en_US"/' "$config"
sleep .7
"$bin" ipc settings
sleep 1
grim "$HOME/english.png"
"$bin" ipc quick
sleep 1
grim "$HOME/english-quick.png"
"$bin" stop
if grep -E 'TypeError|ReferenceError|Binding loop|ERROR scene|WARN scene' "$HOME/qs.log"; then exit 1; fi
echo 'Smoke test passed'
