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

# nvm 安装目录（系统级）
NVM_DIR="${NVM_DIR:-/usr/local/share/nvm}"

# 非 root 用户名（devcontainer 传入 _REMOTE_USER，例如 vscode）
USERNAME="${USERNAME:-"${_REMOTE_USER:-vscode}"}"

# 是否更新系统级 shell rc 文件（bashrc / zshrc）
UPDATE_RC="${UPDATE_RC:-true}"

# 是否通过 apt 安装 Yarn（仅 Debian）
INSTALL_YARN_USING_APT="${INSTALL_YARN_USING_APT:-false}"

# 可配置的仓库地址
NVM_REPO_URL="${NVM_REPO_URL:-https://gitee.com/songtielei/nvm}"
YARN_APT_REPO_URL="${YARN_APT_REPO_URL:-https://dl.yarnpkg.com/debian/}"
YARN_APT_PUBKEY_URL="${YARN_APT_PUBKEY_URL:-https://dl.yarnpkg.com/debian/pubkey.gpg}"

# ---------- 2. 运行前条件检查 ----------
if [ "$(id -u)" -ne 0 ]; then
    echo "错误：此脚本必须以 root 用户执行。" >&2
    exit 1
fi

# ---------- 3. 清理函数 ----------
clean_up() {
    echo "清理 apt 缓存..."
    rm -rf /var/lib/apt/lists/*
}
trap clean_up EXIT

# ---------- 4. 更新 shell 环境 ----------
# 确保登录 shell 能够继承 NVM 环境
setup_login_env() {
    mkdir -p /etc/profile.d
    cat > /etc/profile.d/00-restore-env.sh <<'EOF'
export NVM_DIR="/usr/local/share/nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # 加载 nvm
export PNPM_HOME="/usr/local/share/pnpm"
export PATH="${PNPM_HOME}/bin:${PATH}"
EOF
    chmod 644 /etc/profile.d/00-restore-env.sh
    echo "已生成 /etc/profile.d/00-restore-env.sh"
}

# ---------- 5. RC 文件更新函数 ----------
updaterc() {
    if [ "$UPDATE_RC" != "true" ]; then
        return 0
    fi

    local nvm_init
    nvm_init='export NVM_DIR="/usr/local/share/nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # 加载 nvm
export PNPM_HOME="/usr/local/share/pnpm"
export PATH="${PNPM_HOME}/bin:${PATH}"'

    # 系统级 bashrc
    if [ -f /etc/bash.bashrc ]; then
        if ! grep -q "NVM_DIR" /etc/bash.bashrc 2>/dev/null; then
            printf '\n# NVM setup\n%s\n' "$nvm_init" >> /etc/bash.bashrc
            echo "已更新 /etc/bash.bashrc"
        fi
    fi

    # 系统级 zshrc（如果存在）
    if [ -f /etc/zsh/zshrc ]; then
        if ! grep -q "NVM_DIR" /etc/zsh/zshrc 2>/dev/null; then
            printf '\n# NVM setup\n%s\n' "$nvm_init" >> /etc/zsh/zshrc
            echo "已更新 /etc/zsh/zshrc"
        fi
    fi
}

# ---------- 6. 安装 NVM 与 Node ----------
install_nvm_and_node() {
    if [ ! -d "${NVM_DIR}" ]; then
        echo "安装 nvm 到 ${NVM_DIR} ..."
        mkdir -p "${NVM_DIR}"

        # 使用可配置的仓库地址克隆 nvm
        git clone "${NVM_REPO_URL}" "${NVM_DIR}"

        # 若指定了非 latest 版本，则检出对应标签
        if [ "$NVM_VERSION" != "latest" ]; then
            git -C "${NVM_DIR}" checkout "tags/${NVM_VERSION}" 2>/dev/null ||
                git -C "${NVM_DIR}" checkout "${NVM_VERSION}" ||
                echo "警告：无法切换 nvm 到版本 ${NVM_VERSION}，使用默认分支"
        fi

        # 确保目录权限正确
        chown -R root:root "${NVM_DIR}"
    else
        echo "nvm 已安装于 ${NVM_DIR}，跳过安装步骤"
    fi

    # 加载 nvm 环境
    . "${NVM_DIR}/nvm.sh"

    # 安装指定版本的 Node.js 并设为默认
    echo "安装 Node.js 版本: ${NODE_VERSION} ..."
    nvm install "${NODE_VERSION}"
    nvm alias default "${NODE_VERSION}"
    echo "当前 Node.js 版本: $(node -v)"

    # 创建 nvm 用户组，使非 root 用户也能管理 nvm 版本
    groupadd -r nvm 2>/dev/null || true
    usermod -a -G nvm "${USERNAME}" 2>/dev/null || true
    chown -R root:nvm "${NVM_DIR}"
    chmod -R g+w "${NVM_DIR}"
    find "${NVM_DIR}" -type d -print0 | xargs -0 -n 1 chmod g+s 2>/dev/null || true
}

# ---------- 7. npm 版本安装/更新 ----------
install_npm_version() {
    if [ "$NPM_VERSION" = "none" ]; then
        echo "跳过 npm 版本更新"
        return 0
    fi

    # 确保 nvm 已加载
    . "${NVM_DIR}/nvm.sh"
    local current_node
    current_node=$(node -v | sed 's/v//')

    echo "安装 npm@${NPM_VERSION} ..."
    # npm install -g "npm@${NPM_VERSION}"
    echo "当前 npm 版本: $(npm -v)"
}

# ---------- 8. pnpm 安装 ----------
install_pnpm() {
    if [ "$PNPM_VERSION" = "none" ]; then
        echo "跳过 pnpm 安装"
        return 0
    fi

    . "${NVM_DIR}/nvm.sh"

    # 设置 pnpm 全局 bin 目录到系统级路径，避免 root 家目录不在 PATH 的问题
    export PNPM_HOME="/usr/local/share/pnpm"
    mkdir -p "${PNPM_HOME}"

    echo "安装 pnpm@${PNPM_VERSION} ..."
    npm install -g "pnpm@${PNPM_VERSION}"

    # 将 PNPM_HOME/bin 加入当前会话 PATH
    export PATH="${PNPM_HOME}/bin:${PATH}"
    pnpm config set registry https://registry.npmmirror.com/
    echo "当前 pnpm 版本: $(pnpm -v)"
}

# ---------- 可选：Yarn 安装（Debian apt）----------
install_yarn_apt() {
    if [ "${INSTALL_YARN_USING_APT}" != "true" ]; then
        return 0
    fi

    echo "通过 apt 安装 Yarn ..."
    curl -sS "${YARN_APT_PUBKEY_URL}" | gpg --dearmor > /usr/share/keyrings/yarn-archive-keyring.gpg
    echo "deb [signed-by=/usr/share/keyrings/yarn-archive-keyring.gpg] ${YARN_APT_REPO_URL} stable main" > /etc/apt/sources.list.d/yarn.list
    apt-get update -qq
    apt-get install -y -qq yarn
    echo "Yarn 安装完成: $(yarn -v)"
}

# ---------- 主流程 ----------
echo "更新软件包列表并安装必要依赖..."
apt-get update -qq
apt-get install -y -qq curl git gnupg2 ca-certificates

setup_login_env
install_nvm_and_node
updaterc
install_npm_version
install_pnpm
install_yarn_apt

# ---------- 9. 结束清理与权限修正 ----------
echo "执行清理与权限修正..."
. "${NVM_DIR}/nvm.sh"
# 清理 npm 缓存与 nvm 内部缓存
npm cache clean --force 2>/dev/null || true
nvm cache clear 2>/dev/null || true
# 修正 versions 目录组写权限，便于后续 nvm install 操作
chmod -R g+w "${NVM_DIR}/versions" 2>/dev/null || true

source /etc/profile.d/00-restore-env.sh

echo "======================================="
echo "  Node.js 环境安装完成"
echo "  Node:  $(node -v)"
echo "  npm:   $(npm -v)"
echo "  pnpm:  $(pnpm -v 2>/dev/null || echo '未安装')"
echo "======================================="
echo "请重新登录或执行 source /etc/profile.d/00-restore-env.sh 使环境生效"