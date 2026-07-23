#!/bin/bash
# install.sh - Node.js 安装脚本 (仅限 Debian 系统)
# 功能：安装 NVM、Node.js、npm、pnpm，可选安装 Yarn

set -euo pipefail

# ---------- 1. 环境变量初始化 ----------
# 从环境变量读取用户自定义值，若未设置则使用默认值
VERSION="${VERSION:-}"                  # Node 版本
NPMVERSION="${NPMVERSION:-}"            # npm 版本
PNPMVERSION="${PNPMVERSION:-}"          # pnpm 版本
NVMVERSION="${NVMVERSION:-}"            # nvm 版本

# 设置最终使用的版本
NODE_VERSION="${VERSION:-v22.13}"          # 默认安装 LTS 版 Node
NPM_VERSION="${NPMVERSION:-latest}"        # 默认安装 LTS 版 npm
PNPM_VERSION="${PNPMVERSION:-latest}"   # 默认安装最新 pnpm
NVM_VERSION="${NVMVERSION:-latest}"     # 默认使用 nvm 主分支

# 非 root 用户名（devcontainer 传入 _REMOTE_USER，例如 vscode）
USERNAME="${USERNAME:-"${_REMOTE_USER:-vscode}"}"
NVM_DIR="${NVM_DIR:-$(eval echo ~${USERNAME:-vscode})/.nvm}"
PNPM_HOME="${PNPM_HOME:-$(eval echo ~${USERNAME})/.local/share/pnpm}"

# 是否更新系统级 shell rc 文件（bashrc / zshrc）
UPDATE_RC="${UPDATE_RC:-true}"


clean_up() {
    echo "清理 apt 缓存..."
    rm -rf /var/lib/apt/lists/*
}

setup_login_env() {
    mkdir -p /etc/profile.d
    cat > /etc/profile.d/00-restore-env.sh <<EOF
# NVM setup
export NVM_DIR="${NVM_DIR}"
[ -s "\$NVM_DIR/nvm.sh" ] && \. "\$NVM_DIR/nvm.sh"  # 加载 nvm
export PNPM_HOME="${PNPM_HOME}"
export PATH="\${PNPM_HOME}/bin:\${PATH}"
EOF
    chmod 644 /etc/profile.d/00-restore-env.sh
    echo "已生成 /etc/profile.d/00-restore-env.sh"
}


# ---------- 2. 运行前条件检查 ----------
if [ "$(id -u)" -ne 0 ]; then
    echo "错误：此脚本必须以 root 用户执行。" >&2
    exit 1
fi
BOOTSTRAP_SCRIPT="$(pwd)/bootstrap.sh"
su - "$USERNAME" -c "bash '${BOOTSTRAP_SCRIPT}' '${VERSION}' '${USERNAME}'"

# ---------- 3. 清理函数 ----------

trap clean_up EXIT

# ---------- 4. 更新 shell 环境 ----------
# 确保登录 shell 能够继承 NVM 环境


# ---------- 5. RC 文件更新函数 ----------


# ---------- 6. 安装 NVM 与 Node ----------


# ---------- 7. npm 版本安装/更新 ----------


# ---------- 8. pnpm 安装 ----------


# ---------- 可选：Yarn 安装（Debian apt）----------


setup_login_env
source /etc/profile.d/00-restore-env.sh

# ---------- 9. 结束清理与权限修正 ----------
echo "执行清理与权限修正..."
# . "${NVM_DIR}/nvm.sh"
# 清理 npm 缓存与 nvm 内部缓存
# npm cache clean --force 2>/dev/null || true
# nvm cache clear 2>/dev/null || true

# source /etc/profile.d/00-restore-env.sh

echo "======================================="
echo "  Node.js 环境安装完成"
echo "  Node:  $(node -v)"
echo "  npm:   $(npm -v)"
echo "  pnpm:  $(pnpm -v 2>/dev/null || echo '未安装')"
echo "======================================="
echo "请重新登录或执行 source /etc/profile.d/00-restore-env.sh 使环境生效"

