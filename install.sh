#!/usr/bin/env bash
# Build the Rust launcher beside shell.qml so the checkout remains movable.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
cargo build --locked --release --target-dir target
install -m 755 target/release/osu-pop ./osu-pop
printf 'Start from this directory with ./osu-pop\nOpen settings with ./osu-pop ipc settings\nStop with ./osu-pop stop\n'
