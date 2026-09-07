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
# as uppercase environment variables without separators (旧下划线名保留作手工执行回退).
# 脚本默认值与 devcontainer-feature.json 保持一致(json 为唯一权威源).
PYTHON_VERSION="${VERSION:-"3.12.9"}"
USERNAME="${USERNAME:-"vscode"}"
INSTALL_PYTHON_TOOLS="${INSTALLTOOLS:-"true"}"
ANSIBLE_VERSION="${ANSIBLEVERSION:-"12.3.0"}"
UV_PYTHON_INSTALL_MIRROR="${UVPYTHONINSTALLMIRROR:-${UV_PYTHON_INSTALL_MIRROR:-"https://registry.npmmirror.com/-/binary/python-build-standalone"}}"
PIP_INDEX_URL="${PIPINDEXURL:-${PIP_INDEX_URL:-"https://pypi.tuna.tsinghua.edu.cn/simple"}}"
PIP_TRUSTED_HOST="${PIPTRUSTEDHOST:-${PIP_TRUSTED_HOST:-"pypi.tuna.tsinghua.edu.cn"}}"
# 默认与 json toolsToInstall 一致(可被 TOOLSTOINSTALL 覆写)
TOOLSTOINSTALL="${TOOLSTOINSTALL:-flake8,autopep8,black,yapf,mypy,pydocstyle,pycodestyle,bandit,pipenv,virtualenv,pytest,pylint}"

# Ensure script is run as root
if [ "$(id -u)" -ne 0 ]; then
    echo -e 'Script must be run as root. Use sudo, su, or add "USER root" to your Dockerfile before running this script.'
    exit 1
fi

# 单引号包裹并转义值内单引号(供 su 命令串使用,防注入)
sq() {
    local s="$1"
    s="${s//\'/\'\\\'\'}"
    printf "'%s'" "$s"
}

export UV_PYTHON_INSTALL_MIRROR
export PIP_INDEX_URL
export PIP_TRUSTED_HOST

# 写入全局环境变量(供后续登录 shell 使用)
cat > /etc/profile.d/python-mirrors.sh <<EOF
export UV_PYTHON_INSTALL_MIRROR="${UV_PYTHON_INSTALL_MIRROR}"
export PIP_INDEX_URL="${PIP_INDEX_URL}"
export PIP_TRUSTED_HOST="${PIP_TRUSTED_HOST}"
EOF
chmod 644 /etc/profile.d/python-mirrors.sh

BOOTSTRAP_SCRIPT="$(pwd)/bootstrap.sh"
echo "Running bootstrap script as user: $USERNAME"

# su - 启动 login shell 会重置环境:mirror 与 ansible 版本以 env 前缀显式穿透,
# 使 uv 下载 Python 构建物/工具安装即命中镜像(而非等到下次登录);
# python 版本 / 工具开关 / 工具列表沿用位置参数
ENV_PREFIX="UV_PYTHON_INSTALL_MIRROR=$(sq "$UV_PYTHON_INSTALL_MIRROR") PIP_INDEX_URL=$(sq "$PIP_INDEX_URL")"
ENV_PREFIX="${ENV_PREFIX} PIP_TRUSTED_HOST=$(sq "$PIP_TRUSTED_HOST") ANSIBLE_VERSION=$(sq "$ANSIBLE_VERSION")"

apt-get update; \
apt-get install -y --no-install-recommends \
    # 其它
    python3-pip \
    pipx \
; \
rm -rf /var/lib/apt/lists/*

su - "$USERNAME" -c "${ENV_PREFIX} bash $(sq "$BOOTSTRAP_SCRIPT") $(sq "$PYTHON_VERSION") $(sq "$INSTALL_PYTHON_TOOLS") $(sq "$TOOLSTOINSTALL")"

echo "Done!"
