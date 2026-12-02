#!/usr/bin/env bash
set -euo pipefail
export PATH="$PWD/.flutter-sdk/bin:$PATH"
if [ ! -x .flutter-sdk/bin/flutter ]; then git clone --depth 1 --branch stable https://github.com/flutter/flutter.git .flutter-sdk; fi
flutter config --enable-web
flutter pub get
if [ -n "${SUPABASE_URL:-}" ] && [ -n "${SUPABASE_ANON_KEY:-}" ]; then
 flutter build web --release --dart-define="SUPABASE_URL=$SUPABASE_URL" --dart-define="SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY"
else
 flutter build web --release
fi
