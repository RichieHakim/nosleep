#!/bin/bash
#
# install.sh — install nosleep to /usr/local/bin and optionally disable the
# macOS lock-screen-on-lid-close behavior that nosleep itself cannot reach.
#
# Usage:  ./install.sh
#         curl -fsSL <raw-url>/install.sh | bash
#
# Idempotent: re-running upgrades the installed script in place. Existing
# /usr/local/bin/nosleep is backed up to nosleep.bak before overwriting.

set -euo pipefail

PREFIX="${PREFIX:-/usr/local/bin}"
TARGET="$PREFIX/nosleep"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="$SCRIPT_DIR/nosleep"

# When piped via curl, BASH_SOURCE isn't a real path on disk — fetch the
# script from the same repo over HTTPS instead of failing.
if [[ ! -f "$SOURCE" ]]; then
    RAW_URL="${NOSLEEP_RAW_URL:-https://raw.githubusercontent.com/RichieHakim/nosleep/main/nosleep}"
    echo "Fetching nosleep from $RAW_URL"
    SOURCE="$(mktemp -t nosleep)"
    curl -fsSL "$RAW_URL" -o "$SOURCE"
fi

if [[ "$(uname -s)" != "Darwin" ]]; then
    echo "nosleep is macOS-only (relies on pmset and com.apple.screensaver). Aborting." >&2
    exit 1
fi

echo "Installing $SOURCE -> $TARGET"
if [[ -f "$TARGET" ]]; then
    sudo cp "$TARGET" "$TARGET.bak"
    echo "Backed up existing nosleep to $TARGET.bak"
fi
sudo install -m 0755 -o root -g wheel "$SOURCE" "$TARGET"
echo "Installed: $(ls -la "$TARGET")"

# Optional: disable the modern lock-screen-on-lid-close system. This is
# orthogonal to nosleep and persists across reboots — that's why it's a
# separate, opt-in prompt rather than something nosleep does at runtime.
echo
read -r -p "Also disable macOS screen lock on lid close / screensaver? [y/N] " ans
if [[ "$ans" =~ ^[Yy]$ ]]; then
    echo "Running: sysadminctl -screenLock off -password -"
    echo "  (you'll be prompted for your macOS login password)"
    sysadminctl -screenLock off -password -
    echo "Screen lock disabled. Re-enable later with:"
    echo "  sysadminctl -screenLock <seconds|immediately> -password -"
else
    echo "Skipped screen-lock change. You can run this later if you change your mind:"
    echo "  sysadminctl -screenLock off -password -"
fi

echo
echo "Done. Start with: nosleep    Stop with: Ctrl-C    Reset only: nosleep off"
