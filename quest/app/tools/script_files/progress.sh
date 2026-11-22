#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/python_runtime.sh"
PYTHON_VERSION="${QUEST_PYTHON_VERSION:-3.11}"
VENV_PATH="$SCRIPT_DIR/../../../app_envs/env_progress"
PROGRESS_REPO_PATH="$VENV_PATH/snl_quest_progress"
PROGRESS_REPO_URL="https://github.com/sandialabs/snl-progress.git"
PROGRESS_BRANCH="${QUEST_PROGRESS_BRANCH:-main}"

install_glpk() {
    if command -v glpsol >/dev/null 2>&1; then
        echo "GLPK is already installed."
        return
    fi

    case "$(uname)" in
        Darwin)
            if command -v brew >/dev/null 2>&1; then
                brew install glpk
            else
                echo "Homebrew is required to install GLPK on macOS."
                exit 1
            fi
            ;;
        Linux)
            if command -v apt-get >/dev/null 2>&1; then
                sudo apt-get update
                sudo apt-get install -y glpk-utils libglpk-dev
            elif command -v dnf >/dev/null 2>&1; then
                sudo dnf install -y glpk glpk-devel
            elif command -v pacman >/dev/null 2>&1; then
                sudo pacman -Sy --noconfirm glpk
            else
                echo "Unsupported Linux package manager for GLPK installation."
                exit 1
            fi
            ;;
        *)
            echo "Unsupported operating system: $(uname)"
            exit 1
            ;;
    esac
}

PYTHON_BIN="$(quest_prepare_venv "$VENV_PATH" "$PYTHON_VERSION")"

export PIP_NO_INDEX=0

if [ -d "$PROGRESS_REPO_PATH/.git" ]; then
    echo "Refreshing existing Progress repository..."
    git -C "$PROGRESS_REPO_PATH" fetch --all --tags --prune
    git -C "$PROGRESS_REPO_PATH" reset --hard "origin/$PROGRESS_BRANCH"
else
    rm -rf "$PROGRESS_REPO_PATH"
    git clone --branch "$PROGRESS_BRANCH" "$PROGRESS_REPO_URL" "$PROGRESS_REPO_PATH"
fi

if [ ! -f "$PROGRESS_REPO_PATH/setup.py" ]; then
    echo "Failed to locate Progress sources at '$PROGRESS_REPO_PATH'."
    exit 1
fi

"$PYTHON_BIN" -m pip install "$PROGRESS_REPO_PATH"

install_glpk
