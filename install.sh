#!/bin/bash
# Installs wow-key-fix for the current user. While World of Warcraft is the
# front app, the Slovenian/Croatian keys that crash the WoW Forever Mac client
# are remapped (see README.md). Starts automatically at login.
#
#   curl -fsSL https://raw.githubusercontent.com/KubeljK/wow-key-fix/main/install.sh | bash
#
# Run from a clone instead, it uses ./dist/wow-key-fix if you built one with
# ./build.sh; otherwise it downloads the binary from the latest GitHub release.
set -euo pipefail

REPO="KubeljK/wow-key-fix"
DIR="$HOME/Library/Application Support/WowKeyFix"
PLIST="$HOME/Library/LaunchAgents/local.wowkeyfix.plist"
LABEL="gui/$(id -u)/local.wowkeyfix"

[ "$(uname -s)" = "Darwin" ] || { echo "wow-key-fix only runs on macOS." >&2; exit 1; }
major=$(sw_vers -productVersion | cut -d. -f1)
[ "$major" -ge 13 ] || { echo "wow-key-fix needs macOS 13 or newer." >&2; exit 1; }

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# 1. Get the binary: a local build if there is one, else the latest release.
src_dir=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
  src_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi
if [ -n "$src_dir" ] && [ -x "$src_dir/dist/wow-key-fix" ]; then
  echo "Using local build: $src_dir/dist/wow-key-fix"
  cp "$src_dir/dist/wow-key-fix" "$tmp/wow-key-fix"
else
  base="https://github.com/$REPO/releases/latest/download"
  echo "Downloading the latest release of wow-key-fix..."
  curl -fsSL "$base/wow-key-fix" -o "$tmp/wow-key-fix"
  curl -fsSL "$base/wow-key-fix.sha256" -o "$tmp/wow-key-fix.sha256"
  (cd "$tmp" && shasum -a 256 -c wow-key-fix.sha256 >/dev/null) \
    || { echo "Checksum mismatch: the download is damaged. Try again." >&2; exit 1; }
fi

# 2. Stop a running copy (from an earlier install) and wait until it is gone.
if launchctl print "$LABEL" >/dev/null 2>&1; then
  launchctl bootout "$LABEL" 2>/dev/null || true
  for _ in $(seq 1 20); do launchctl print "$LABEL" >/dev/null 2>&1 || break; sleep 0.25; done
fi

# 3. Install the binary and a LaunchAgent that keeps it running.
mkdir -p "$DIR" "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"
rm -f "$DIR/wow-key-fix.swift"   # left by the old zip version
cp "$tmp/wow-key-fix" "$DIR/wow-key-fix"
chmod +x "$DIR/wow-key-fix"
xattr -c "$DIR/wow-key-fix" 2>/dev/null || true   # drop the "downloaded from the internet" flag

cat > "$PLIST" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key><string>local.wowkeyfix</string>
    <key>ProgramArguments</key><array><string>$DIR/wow-key-fix</string></array>
    <key>RunAtLoad</key><true/>
    <key>KeepAlive</key><true/>
    <key>ProcessType</key><string>Interactive</string>
    <key>StandardErrorPath</key><string>$HOME/Library/Logs/wow-key-fix.log</string>
</dict>
</plist>
PL

for _ in 1 2 3; do launchctl bootstrap "gui/$(id -u)" "$PLIST" 2>/dev/null && break; sleep 1; done
sleep 1
if launchctl print "$LABEL" 2>/dev/null | grep -q "state = running"; then
  echo "wow-key-fix is installed and running."
  echo "In WoW: Š types S; Đ Č Ć Ž and the key left of 1 become F13-F17."
else
  echo "Installed, but it is not running. See ~/Library/Logs/wow-key-fix.log" >&2
  exit 1
fi
