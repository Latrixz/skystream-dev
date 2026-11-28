#!/bin/sh
# Runs SkyStream as a macOS desktop app (debug).
export PATH="$HOME/development/flutter/bin:$PATH"
cd "$(dirname "$0")" || exit 1
exec flutter run -d macos
