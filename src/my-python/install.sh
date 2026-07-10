#!/usr/bin/env bash
#-------------------------------------------------------------------------------------------------------------
# Copyright (c) Microsoft Corporation. All rights reserved.
# Licensed under the MIT License.
#-------------------------------------------------------------------------------------------------------------
#
# Optimized version for devcontainer-feature "python" using uv and pipx.
# Assumes base image already has pipx installed.
# Python versions are installed via uv (pre-built binaries).
# PIPX_DEFAULT_PYTHON and PIPX_HOME are set globally.

set -e

# -------------------------------
# 1. Configuration & environment
# -------------------------------

# User inputs from devcontainer-feature.json
PYTHON_VERSION="${VERSION:-"latest"}"
INSTALL_PYTHON_TOOLS="${INSTALLTOOLS:-"true"}"
PYTHON_INSTALL_PATH="${INSTALLPATH:-"/usr/local/python"}"
OVERRIDE_DEFAULT_VERSION="${OVERRIDEDEFAULTVERSION:-"true"}"
USERNAME="${USERNAME:-"${_REMOTE_USER:-"automatic"}"}"
UPDATE_RC="${UPDATE_RC:-"true"}"
INSTALL_JUPYTERLAB="${INSTALLJUPYTERLAB:-"false"}"
CONFIGURE_JUPYTERLAB_ALLOW_ORIGIN="${CONFIGUREJUPYTERLABALLOWORIGIN:-""}"
ADDITIONAL_VERSIONS="${ADDITIONALVERSIONS:-""}"

# Default tools to install via pipx (can be overridden by TOOLSTOINSTALL)
IFS="," read -r -a DEFAULT_UTILS <<< "${TOOLSTOINSTALL:-flake8,autopep8,black,yapf,mypy,pydocstyle,pycodestyle,bandit,pipenv,virtualenv,pytest}"

# Use Tsinghua PyPI mirror to speed up installs (can be overridden by user)
export PIP_INDEX_URL="${PIP_INDEX_URL:-https://pypi.tuna.tsinghua.edu.cn/simple}"
export PIP_TRUSTED_HOST="${PIP_TRUSTED_HOST:-pypi.tuna.tsinghua.edu.cn}"

# Set default pipx locations
export PIPX_HOME="${PIPX_HOME:-"/usr/local/py-utils"}"
export PIPX_BIN_DIR="${PIPX_HOME}/bin"
export PIPX_DEFAULT_PYTHON=""  # Will be set after Python installation

# -------------------------------
# 2. Helper functions
# -------------------------------

# Ensure script is run as root
if [ "$(id -u)" -ne 0 ]; then
    echo -e 'Script must be run as root. Use sudo, su, or add "USER root" to your Dockerfile before running this script.'
    exit 1
fi

# Determine the non-root user
if [ "${USERNAME}" = "auto" ] || [ "${USERNAME}" = "automatic" ]; then
    USERNAME=""
    POSSIBLE_USERS=("vscode" "node" "codespace" "$(awk -v val=1000 -F ":" '$3==val{print $1}' /etc/passwd)")
    for CURRENT_USER in "${POSSIBLE_USERS[@]}"; do
        if id -u "${CURRENT_USER}" > /dev/null 2>&1; then
            USERNAME="${CURRENT_USER}"
            break
        fi
    done
    [ -z "${USERNAME}" ] && USERNAME="root"
elif [ "${USERNAME}" = "none" ] || ! id -u "${USERNAME}" > /dev/null 2>&1; then
    USERNAME="root"
fi

# Update shell rc files with new environment variables
updaterc() {
    local _bashrc _zshrc
    if [ "${UPDATE_RC}" = "true" ]; then
        if [ -f "/etc/bash.bashrc" ]; then
            _bashrc="/etc/bash.bashrc"
        elif [ -f "/etc/bashrc" ]; then
            _bashrc="/etc/bashrc"
        fi
        if [ -f "/etc/zsh/zshrc" ]; then
            _zshrc="/etc/zsh/zshrc"
        elif [ -f "/etc/zshrc" ]; then
            _zshrc="/etc/zshrc"
        fi
        if [ -n "${_bashrc}" ] && ! grep -q "$1" "${_bashrc}"; then
            echo -e "$1" >> "${_bashrc}"
        fi
        if [ -n "${_zshrc}" ] && ! grep -q "$1" "${_zshrc}"; then
            echo -e "$1" >> "${_zshrc}"
        fi
    fi
}

# Create symlink for current version and set default
add_symlink() {
    local version_path="${PYTHON_INSTALL_PATH}/${PYTHON_VERSION}"
    local current_path="${PYTHON_INSTALL_PATH}/current"
    if [ ! -d "${current_path}" ]; then
        ln -s -r "${version_path}" "${current_path}"
    elif [ "${OVERRIDE_DEFAULT_VERSION}" = "true" ]; then
        rm -f "${current_path}"
        ln -s -r "${version_path}" "${current_path}"
    fi
}

# Execute command as the non-root user if needed
sudo_if() {
    if [ "$(id -u)" -eq 0 ] && [ "${USERNAME}" != "root" ]; then
        su - "${USERNAME}" -c "$*"
    else
        "$@"
    fi
}

# -------------------------------
# 3. Install Python using uv
# -------------------------------

install_using_uv() {
    local version="$1"
    local install_path="${PYTHON_INSTALL_PATH}/${version}"
    if [ -d "${install_path}" ]; then
        echo "(!) Python version ${version} already exists at ${install_path}"
        return
    fi

    echo "(*) Installing Python ${version} using uv..."

    # Ensure uv is available (base image has pipx)
    if ! command -v uv >/dev/null 2>&1; then
        echo "(*) Installing uv via pipx..."
        pipx install uv
    fi

    # Download and install Python (pre-built binaries)
    uv python install "${version}"
    local uv_python_path
    uv_python_path=$(uv python find "${version}")
    if [ -z "${uv_python_path}" ] || [ ! -f "${uv_python_path}" ]; then
        echo "(!) Failed to locate Python ${version} installed by uv"
        exit 1
    fi

    # Create symlink structure to match devcontainer conventions
    mkdir -p "${install_path}/bin"
    local uv_install_dir
    uv_install_dir=$(dirname "$(dirname "${uv_python_path}")")

    # Symlink common binaries
    for bin in python3 python pip3 pip idle3 idle pydoc3 pydoc python3-config python-config; do
        if [ -f "${uv_install_dir}/bin/${bin}" ]; then
            ln -sf "${uv_install_dir}/bin/${bin}" "${install_path}/bin/${bin}"
        fi
    done
    # Ensure python -> python3 symlink
    if [ ! -f "${install_path}/bin/python" ]; then
        ln -sf "${install_path}/bin/python3" "${install_path}/bin/python"
    fi
    # Ensure pip3 -> python3 -m pip fallback
    if [ ! -f "${install_path}/bin/pip3" ]; then
        cat > "${install_path}/bin/pip3" << 'EOF'
#!/usr/bin/env bash
exec python3 -m pip "$@"
EOF
        chmod +x "${install_path}/bin/pip3"
        ln -sf "${install_path}/bin/pip3" "${install_path}/bin/pip"
    fi
}

# -------------------------------
# 4. Main installation steps
# -------------------------------

# Create the Python install directory and set group ownership
mkdir -p "${PYTHON_INSTALL_PATH}"
groupadd -r python 2>/dev/null || true
usermod -a -G python "${USERNAME}"

# Install the primary Python version
if [ "${PYTHON_VERSION}" != "none" ]; then
    install_using_uv "${PYTHON_VERSION}"
    # Set current symlink
    add_symlink
    # Set PIPX_DEFAULT_PYTHON to the current Python
    PIPX_DEFAULT_PYTHON="${PYTHON_INSTALL_PATH}/current/bin/python3"
    export PIPX_DEFAULT_PYTHON
    # Update PATH for this session
    export PATH="${PYTHON_INSTALL_PATH}/current/bin:${PIPX_BIN_DIR}:${PATH}"

    # Install additional versions (if any) without overriding default
    if [ -n "${ADDITIONAL_VERSIONS}" ]; then
        OLDIFS=$IFS
        IFS=","
        for extra_version in ${ADDITIONAL_VERSIONS}; do
            install_using_uv "${extra_version}"
        done
        IFS=$OLDIFS
    fi

    # Set proper permissions
    chown -R "${USERNAME}:python" "${PYTHON_INSTALL_PATH}"
    chmod -R g+r+w "${PYTHON_INSTALL_PATH}"
    find "${PYTHON_INSTALL_PATH}" -type d -print0 | xargs -0 -n 1 chmod g+s

    # Update rc files
    updaterc "export PYTHON_PATH=\"${PYTHON_INSTALL_PATH}/current\""
    updaterc "export PIPX_HOME=\"${PIPX_HOME}\""
    updaterc "export PIPX_BIN_DIR=\"${PIPX_BIN_DIR}\""
    updaterc "export PIPX_DEFAULT_PYTHON=\"${PYTHON_INSTALL_PATH}/current/bin/python3\""
    updaterc "if [[ \"\${PATH}\" != *\"${PYTHON_INSTALL_PATH}/current/bin\"* ]]; then export PATH=\"${PYTHON_INSTALL_PATH}/current/bin:\${PATH}\"; fi"
    updaterc "if [[ \"\${PATH}\" != *\"${PIPX_BIN_DIR}\"* ]]; then export PATH=\"\${PATH}:${PIPX_BIN_DIR}\"; fi"
else
    echo "(!) Skipping Python installation because VERSION=none"
    exit 0
fi

# -------------------------------
# 5. Install Python tools via pipx
# -------------------------------

if [ "${INSTALL_PYTHON_TOOLS}" = "true" ]; then
    echo "(*) Installing Python tools via pipx..."
    # Ensure pipx group and directories
    groupadd -r pipx 2>/dev/null || true
    usermod -a -G pipx "${USERNAME}"
    mkdir -p "${PIPX_BIN_DIR}"
    chown -R "${USERNAME}:pipx" "${PIPX_HOME}"
    chmod -R g+r+w "${PIPX_HOME}"
    find "${PIPX_HOME}" -type d -print0 | xargs -0 -n 1 chmod g+s

    # Upgrade pip for the current Python (if not using system version)
    if [ "${PYTHON_VERSION}" != "os-provided" ] && [ "${PYTHON_VERSION}" != "system" ]; then
        echo "Upgrading pip..."
        "${PIPX_DEFAULT_PYTHON}" -m pip install --no-cache-dir --upgrade pip
    fi

    # Install each tool (skip if already installed)
    for util in "${DEFAULT_UTILS[@]}"; do
        if ! command -v "${util}" >/dev/null 2>&1; then
            echo "Installing ${util}..."
            pipx install --system-site-packages --pip-args '--no-cache-dir --force-reinstall' "${util}"
        else
            echo "${util} already installed. Skipping."
        fi
    done
fi

# -------------------------------
# 6. Install JupyterLab (optional)
# -------------------------------

if [ "${INSTALL_JUPYTERLAB}" = "true" ]; then
    echo "(*) Installing JupyterLab..."
    if [ -z "${PIPX_DEFAULT_PYTHON}" ]; then
        echo "(!) Python not found, cannot install JupyterLab."
        exit 1
    fi

    INSTALL_UNDER_ROOT=true
    if [ "$(id -u)" -eq 0 ] && [ "${USERNAME}" != "root" ]; then
        INSTALL_UNDER_ROOT=false
    fi

    # Install JupyterLab and git extension
    if [ "${INSTALL_UNDER_ROOT}" = true ]; then
        "${PIPX_DEFAULT_PYTHON}" -m pip install --upgrade --no-cache-dir jupyterlab jupyterlab-git
    else
        sudo_if "${PIPX_DEFAULT_PYTHON}" -m pip install --user --upgrade --no-cache-dir jupyterlab jupyterlab-git
        # Symlink .local/bin to /usr/local/jupyter
        local user_local_bin="/home/${USERNAME}/.local/bin"
        if [ -d "${user_local_bin}" ]; then
            ln -sf "${user_local_bin}" /usr/local/jupyter
        else
            echo "Warning: ${user_local_bin} not found, JupyterLab may not be in PATH for root."
        fi
    fi

    # Configure allow_origin if provided
    if [ -n "${CONFIGURE_JUPYTERLAB_ALLOW_ORIGIN}" ]; then
        local config_dir
        if [ "${INSTALL_UNDER_ROOT}" = true ]; then
            config_dir="/root/.jupyter"
        else
            config_dir="/home/${USERNAME}/.jupyter"
        fi
        local config_file="${config_dir}/jupyter_server_config.py"
        mkdir -p "${config_dir}"
        touch "${config_file}"
        grep -q "c.ServerApp.allow_origin" "${config_file}" || \
            echo "c.ServerApp.allow_origin = '${CONFIGURE_JUPYTERLAB_ALLOW_ORIGIN}'" >> "${config_file}"
        grep -q "c.NotebookApp.allow_origin" "${config_file}" || \
            echo "c.NotebookApp.allow_origin = '${CONFIGURE_JUPYTERLAB_ALLOW_ORIGIN}'" >> "${config_file}"
    fi
fi

echo "Done!"