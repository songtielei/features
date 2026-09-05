#!/usr/bin/env bash
#-------------------------------------------------------------------------------------------------------------
# Copyright (c) Microsoft Corporation. All rights reserved.
# Licensed under the MIT License.
#-------------------------------------------------------------------------------------------------------------
#
# Optimized version for devcontainer-feature "python" using uv and pipx.
# Assumes base image already has pipx installed.


set -e

# User inputs from devcontainer-feature.json. Feature option names are exposed
# as uppercase environment variables without separators.
PYTHON_VERSION="${VERSION:-"3.14.6"}"
USERNAME="${USERNAME:-"vscode"}"
INSTALL_PYTHON_TOOLS="${INSTALLTOOLS:-"true"}"
UV_PYTHON_INSTALL_MIRROR="${UVPYTHONINSTALLMIRROR:-${UV_PYTHON_INSTALL_MIRROR:-"https://registry.npmmirror.com/-/binary/python-build-standalone"}}"
PIP_INDEX_URL="${PIPINDEXURL:-${PIP_INDEX_URL:-"https://pypi.tuna.tsinghua.edu.cn/simple"}}"
PIP_TRUSTED_HOST="${PIPTRUSTEDHOST:-${PIP_TRUSTED_HOST:-"pypi.tuna.tsinghua.edu.cn"}}"
# Default tools to install via pipx (can be overridden by TOOLSTOINSTALL)
TOOLSTOINSTALL="${TOOLSTOINSTALL:-flake8,autopep8,black,yapf,mypy,pydocstyle,pycodestyle,bandit,pytest}"


# Local archive directory for offline Python installation
# If set, the script will look for pre-downloaded python-build-standalone tarballs
# matching the pattern: cpython-<version>+<date>-<triplet>-install_only_stripped.tar.gz
# UV_PYTHON_INSTALL_MIRROR="${UV_PYTHON_INSTALL_MIRROR:-"file://$(pwd)/"}"
export UV_PYTHON_INSTALL_MIRROR

# Use Tsinghua PyPI mirror to speed up installs (can be overridden by user)
export PIP_INDEX_URL
export PIP_TRUSTED_HOST

# 写入全局环境变量（新加入）
cat > /etc/profile.d/python-mirrors.sh <<EOF
export UV_PYTHON_INSTALL_MIRROR="${UV_PYTHON_INSTALL_MIRROR}"
export PIP_INDEX_URL="${PIP_INDEX_URL}"
export PIP_TRUSTED_HOST="${PIP_TRUSTED_HOST}"
EOF
chmod 644 /etc/profile.d/python-mirrors.sh

# Ensure script is run as root
if [ "$(id -u)" -ne 0 ]; then
    echo -e 'Script must be run as root. Use sudo, su, or add "USER root" to your Dockerfile before running this script.'
    exit 1
fi
BOOTSTRAP_SCRIPT="$(pwd)/bootstrap.sh"
echo "Running bootstrap script as user: $USERNAME"
su - "$USERNAME" -c "bash '${BOOTSTRAP_SCRIPT}' '${PYTHON_VERSION}' '${INSTALL_PYTHON_TOOLS}' '${TOOLSTOINSTALL}'"

echo "Done!"