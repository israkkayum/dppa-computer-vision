#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
project_dir="$(cd "${script_dir}/.." && pwd)"

"${script_dir}/setup_android_backend.sh"

cd "$project_dir"
exec flutter run \
  --dart-define="BACKEND_URL=http://127.0.0.1:${BACKEND_PORT:-4000}" \
  "$@"
