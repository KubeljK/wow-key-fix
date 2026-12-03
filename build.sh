#!/bin/bash
# Builds a universal (Apple Silicon + Intel) wow-key-fix binary into dist/.
# Needs Xcode or the Command Line Tools (xcode-select --install).
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p dist build
swiftc -O -target arm64-apple-macos13  Sources/wow-key-fix.swift -o build/wow-key-fix-arm64
swiftc -O -target x86_64-apple-macos13 Sources/wow-key-fix.swift -o build/wow-key-fix-x86_64
lipo -create build/wow-key-fix-arm64 build/wow-key-fix-x86_64 -output dist/wow-key-fix
codesign --force --sign - dist/wow-key-fix
(cd dist && shasum -a 256 wow-key-fix > wow-key-fix.sha256)
lipo -info dist/wow-key-fix
cat dist/wow-key-fix.sha256
