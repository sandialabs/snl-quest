#!/bin/bash
#
# Resolve a user-managed Python interpreter for an application environment.
# The main QuESt process may use a different Python version.

set -e

quest_runtime_root() {
    if [ -n "${QUEST_RUNTIME_ROOT:-}" ]; then
        printf '%s\n' "$QUEST_RUNTIME_ROOT"
        return
    fi

    case "$(uname -s)" in
        Darwin)
            printf '%s\n' "${XDG_CACHE_HOME:-$HOME/Library/Caches}/QuESt/python"
            ;;
        *)
            printf '%s\n' "${XDG_CACHE_HOME:-$HOME/.cache}/QuESt/python"
            ;;
    esac
}

quest_uv() {
    local runtime_root
    runtime_root="$(quest_runtime_root)"
    mkdir -p "$runtime_root"

    if command -v uv >/dev/null 2>&1; then
        command -v uv
        return
    fi

    if [ -x "$runtime_root/uv" ]; then
        printf '%s\n' "$runtime_root/uv"
        return
    fi

    if ! command -v curl >/dev/null 2>&1; then
        echo "curl is required to install the user Python manager (uv)." >&2
        return 1
    fi

    echo "Installing the user Python manager (uv)..." >&2
    UV_INSTALL_DIR="$runtime_root" UV_NO_MODIFY_PATH=1 \
        sh -c 'curl -LsSf https://astral.sh/uv/install.sh | sh' >&2

    if [ ! -x "$runtime_root/uv" ]; then
        echo "uv installation completed, but its executable was not found at '$runtime_root/uv'." >&2
        return 1
    fi

    printf '%s\n' "$runtime_root/uv"
}

quest_managed_python() {
    local version="${1:?Python version is required}"
    local uv_bin
    uv_bin="$(quest_uv)"
    "$uv_bin" python install "$version" >&2
    "$uv_bin" python find "$version"
}

quest_prepare_venv() {
    local venv_path="${1:?Virtual environment path is required}"
    local version="${2:?Python version is required}"
    local uv_bin
    local runtime_python
    local existing_version
    local python_path

    uv_bin="$(quest_uv)"
    runtime_python="$("$uv_bin" python install "$version" >/dev/null && "$uv_bin" python find "$version")"
    python_path="$venv_path/bin/python"

    if [ -x "$python_path" ]; then
        existing_version="$("$python_path" -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")' 2>/dev/null || true)"
        if [ "$existing_version" != "$version" ]; then
            echo "Existing environment uses Python ${existing_version:-unknown}; recreating it with Python $version..." >&2
            rm -rf "$venv_path"
        fi
    elif [ -d "$venv_path" ]; then
        echo "Existing environment is incomplete; recreating it..." >&2
        rm -rf "$venv_path"
    fi

    if [ ! -x "$python_path" ]; then
        "$uv_bin" venv --seed --python "$runtime_python" "$venv_path"
    fi

    printf '%s\n' "$python_path"
}
