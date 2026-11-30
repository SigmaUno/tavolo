#!/usr/bin/env bash
set -euo pipefail

if ! command -v cargo >/dev/null; then
    . "$HOME/.cargo/env"
fi
cd "$(dirname "$0")/.."
cargo build --locked --release

bin_dir="$HOME/.local/bin"
data_dir="${XDG_DATA_HOME:-$HOME/.local/share}"
install -Dm755 "${CARGO_TARGET_DIR:-target}/release/tavolo" "$bin_dir/tavolo"
scripts/bundle-pgls.sh "$bin_dir"
scripts/bundle-sqls.sh "$bin_dir"
install -Dm644 assets/icon/tavolo-1024.png "$data_dir/icons/hicolor/1024x1024/apps/tavolo.png"
install -Dm644 assets/icon/Tavolo.icon/Assets/tavolo.svg "$data_dir/icons/hicolor/scalable/apps/tavolo.svg"
install -Dm644 assets/linux/tavolo.desktop "$data_dir/applications/tavolo.desktop"
echo "Installed Tavolo to $bin_dir/tavolo"
