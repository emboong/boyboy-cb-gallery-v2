#!/bin/bash
set -euo pipefail

# Vercel does not ship Flutter, so install a pinned SDK on first run.
FLUTTER_VERSION="${FLUTTER_VERSION:-3.47.2}"
FLUTTER_DIR="$HOME/flutter-sdk"

if [ ! -x "$FLUTTER_DIR/bin/flutter" ]; then
  echo "Installing Flutter $FLUTTER_VERSION..."
  git clone --depth 1 --branch "$FLUTTER_VERSION" \
    https://github.com/flutter/flutter.git "$FLUTTER_DIR"
fi

export PATH="$FLUTTER_DIR/bin:$PATH"

flutter config --no-analytics
flutter pub get
flutter build web --release
