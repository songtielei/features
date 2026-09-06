#!/usr/bin/env bash
#-------------------------------------------------------------------------------------------------------------
# Copyright (c) Microsoft Corporation. All rights reserved.
# Licensed under the MIT License.
#-------------------------------------------------------------------------------------------------------------
#
# Optimized version for devcontainer-feature "python" using uv and pipx.
# Assumes base image already has pipx installed.

set -e

PYTHON_VERSION=$1
INSTALL_PYTHON_TOOLS=$2
TOOLSTOINSTALL=$3
# Ansible 版本由 install.sh 以 env 前缀穿透传入;未传入(手工执行)时默认与 json ansibleVersion 一致
ANSIBLE_VERSION="${ANSIBLE_VERSION:-12.3.0}"
IFS="," read -r -a DEFAULT_UTILS <<< "${TOOLSTOINSTALL}"

echo "bootstrapping for $HOME"
# Update shell rc files with new environment variables
updaterc() {
    local _bashrc _zshrc
    if [ -f "$HOME/.bashrc" ]; then
        _bashrc="$HOME/.bashrc"
    fi
    if [ -f "$HOME/.zshrc" ]; then
        _zshrc="$HOME/.zshrc"
    fi
    echo "bashrc: ${_bashrc:-"not found"}, zshrc: ${_zshrc:-"not found"}"
    echo "Updating shell rc files with: $1"
    if [ -n "${_bashrc}" ] && ! grep -qF "$1" "${_bashrc}"; then
        echo -e "$1" >> "${_bashrc}"
    fi
    if [ -n "${_zshrc}" ] && ! grep -qF "$1" "${_zshrc}"; then
        echo -e "$1" >> "${_zshrc}"
    fi
}

# -------------------------------
# 4. Main installation steps
# -------------------------------
pipx install --include-deps "ansible==${ANSIBLE_VERSION}"
pipx install uv
pipx ensurepath
# 立即修正当前 PATH
if ! echo "$PATH" | grep -q "$HOME/.local/bin"; then
    export PATH="$HOME/.local/bin:$PATH"
fi

if [ "${PYTHON_VERSION}" == "none" ]; then
    echo "(!) Skipping Python installation because VERSION=none"
    exit 0
fi

uv venv $HOME/.venv --python "${PYTHON_VERSION}" --force

# Update rc files
# Shell RC 文件（RC 全称 Run Commands）是 Shell 的启动配置文件。
# .bashrc：每次打开新的交互式终端（比如新建一个标签页）都会执行。
# .bash_profile（或 .profile）：仅在登录 Shell 时执行（比如通过 SSH 远程连接，或 macOS 打开终端时的首次启动）。
updaterc "export VIRTUAL_ENV=$HOME/.venv"
updaterc "export UV_PROJECT_ENVIRONMENT=$HOME/.venv"
updaterc "source $HOME/.venv/bin/activate"

# -------------------------------
# 5. Install Python tools via pipx
# -------------------------------

if [ "${INSTALL_PYTHON_TOOLS}" = "true" ]; then
    echo "(*) Installing Python tools via pipx..."
    # Install each tool (skip if already installed);单个失败记警告继续,
    # 避免镜像/网络单点失败拖垮整个工具列表
    for util in "${DEFAULT_UTILS[@]}"; do
        if ! command -v "${util}" >/dev/null 2>&1; then
            echo "Installing ${util}..."
            if ! pipx install --include-deps "${util}"; then
                echo "警告:安装 ${util} 失败,继续下一个" >&2
            fi
        else
            echo "${util} already installed. Skipping."
        fi
    done
fi
