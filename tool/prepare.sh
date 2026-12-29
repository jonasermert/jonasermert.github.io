#!/usr/bin/env bash
set -eu
base=https://raw.githubusercontent.com/google/fonts/main/ofl
curl -fsSL --retry 3 "$base/dmsans/DMSans%5Bopsz,wght%5D.ttf" -o fonts/DM.ttf
curl -fsSL --retry 3 "$base/jetbrainsmono/JetBrainsMono%5Bwght%5D.ttf" -o fonts/Mono.ttf
shasum -a 256 -c fonts/checksums
