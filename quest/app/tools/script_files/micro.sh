#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/python_runtime.sh"
PYTHON_VERSION="${QUEST_PYTHON_VERSION:-3.10}"
VENV_PATH="$SCRIPT_DIR/../../../app_envs/env_micro"

install_native_dependencies() {
    if [ "$(uname -s)" != "Darwin" ]; then
        return
    fi

    if ! command -v brew >/dev/null 2>&1; then
        echo "Homebrew is required to install Microgrid's Cairo dependencies." >&2
        exit 1
    fi

    if ! command -v pkg-config >/dev/null 2>&1; then
        brew install pkg-config
    fi

    if ! brew list cairo >/dev/null 2>&1; then
        brew install cairo
    fi
}

install_native_dependencies
PYTHON_BIN="$(quest_prepare_venv "$VENV_PATH" "$PYTHON_VERSION")"

"$PYTHON_BIN" -m pip install quest-ssim==1.0.0b3
# The app imports the KivyMD 1.x list API.
"$PYTHON_BIN" -m pip install "kivymd<2" "setuptools<81"
# quest-ssim still imports the deprecated pkg_resources API at launch.
"$PYTHON_BIN" -m pip install "setuptools<81"
