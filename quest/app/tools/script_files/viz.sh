#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/python_runtime.sh"
PYTHON_VERSION="${QUEST_PYTHON_VERSION:-3.11}"
VENV_PATH="$SCRIPT_DIR/../../../app_envs/env_viz"
REQ_PATH="$SCRIPT_DIR/../reqs/viz_requirements.txt"

PYTHON_BIN="$(quest_prepare_venv "$VENV_PATH" "$PYTHON_VERSION")"

"$PYTHON_BIN" -m pip install -r "$REQ_PATH"
