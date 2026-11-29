#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
godot="${GODOT:-godot}"
temporary="$(mktemp -d)"
trap 'rm -rf "$temporary"' EXIT
export XDG_DATA_HOME="$temporary" PET_TEST_PROFILE="$temporary"
"$godot" --headless --path . --editor --import --quit
"$godot" --path . "${@---headless}" res://tests/smoke.tscn
