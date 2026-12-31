#!/usr/bin/env bash

# #
#   Ntfy Desktop build script (Tauri / Rust)
#
#   builds Linux installers; use build.bat for Windows.
#   Tauri cannot cross-compile desktop bundles; run it on every target OS
#   (or use the "Build Tauri" GitHub workflow).
#
#   needs:  Rust (https://rustup.rs)
#           Linux: libwebkit2gtk-4.1-dev libgtk-3-dev libayatana-appindicator3-dev
#                  librsvg2-dev libssl-dev libdbus-1-dev pkg-config
#
#   usage:  ./build.sh              run tests, then build installers
#           ./build.sh --debug      extra arguments are passed to `cargo tauri build`
# #

set -euo pipefail

if [[ "$(uname -s)" != "Linux" ]]; then
    echo "[ERROR] This script supports Linux only. Use build.bat on Windows."
    exit 1
fi

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${script_dir}/src-tauri"

echo
echo "============================================================================="
echo "                         NTFY DESKTOP BUILD SCRIPT"
echo "============================================================================="
echo

if ! command -v cargo >/dev/null 2>&1; then
    echo "[ERROR] Rust (cargo) not found. Install it from https://rustup.rs"
    exit 1
fi

if ! cargo tauri --version >/dev/null 2>&1; then
    echo "[INSTALL] Tauri CLI not found, installing (one time, takes a few minutes)..."
    cargo install tauri-cli --version "^2" --locked
fi

echo "[TEST] Running unit tests..."
cargo test --locked

echo "[BUILD] Building installers..."
cargo tauri build "$@"

echo
echo "[OK] Done. Installers are in: ${script_dir}/src-tauri/target/release/bundle"
