#!/usr/bin/env bash
set -euo pipefail
export PATH="$PWD/.flutter-sdk/bin:$PATH"
if [ ! -x .flutter-sdk/bin/flutter ]; then git clone --depth 1 --branch stable https://github.com/flutter/flutter.git .flutter-sdk; fi
flutter config --enable-web
flutter pub get
flutter build web --release
