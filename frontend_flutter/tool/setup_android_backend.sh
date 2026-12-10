#!/usr/bin/env bash
set -euo pipefail

backend_port="${BACKEND_PORT:-4000}"

if command -v adb >/dev/null 2>&1; then
  adb_bin="$(command -v adb)"
elif [[ -x "${ANDROID_HOME:-}/platform-tools/adb" ]]; then
  adb_bin="${ANDROID_HOME}/platform-tools/adb"
elif [[ -x "${ANDROID_SDK_ROOT:-}/platform-tools/adb" ]]; then
  adb_bin="${ANDROID_SDK_ROOT}/platform-tools/adb"
elif [[ -x "$HOME/Library/Android/sdk/platform-tools/adb" ]]; then
  adb_bin="$HOME/Library/Android/sdk/platform-tools/adb"
else
  echo "ADB was not found. Install Android SDK Platform Tools." >&2
  exit 1
fi

if ! curl --silent --fail --connect-timeout 3 \
  "http://127.0.0.1:${backend_port}/health" >/dev/null; then
  echo "Backend is not running on port ${backend_port}." >&2
  echo "Start it with: cd backend && npm run dev" >&2
  exit 1
fi

device_count="$(
  "$adb_bin" devices |
    awk 'NR > 1 && $2 == "device" { count++ } END { print count + 0 }'
)"

if [[ "$device_count" -eq 0 ]]; then
  echo "No authorized Android device is connected." >&2
  echo "Connect the phone by USB and enable USB debugging." >&2
  exit 1
fi

"$adb_bin" reverse "tcp:${backend_port}" "tcp:${backend_port}"

echo "Android backend forwarding is ready:"
echo "  Device http://127.0.0.1:${backend_port}"
echo "  -> Mac http://127.0.0.1:${backend_port}"
