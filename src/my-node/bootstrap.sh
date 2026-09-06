#!/bin/bash

# ---- 参数:第 1 个位置参数 = Node 版本(install.sh 以位置参数传入)----
# 未传入(手工直接执行 bootstrap)时回退 env VERSION / json 默认
NODE_VERSION="${1:-${VERSION:-v22.13}}"       # 默认与 json version 一致

# ---- 由 install.sh 经 su env 前缀穿透传入;未传入(手工执行)时默认与 json 一致 ----
NVM_DIR="${NVM_DIR:-$HOME/.nvm}"                                       # nvm 安装目录(json nvmInstallPath 为空时的默认)
NVM_VERSION="${NVM_VERSION:-0.40.5}"                                   # 与 json nvmVersion 一致
NVM_REPO_URL="${NVM_REPO_URL:-https://gitee.com/songtielei/nvm}"       # 与 json nvmRepoUrl 一致(默认 gitee 镜像)
PNPM_VERSION="${PNPM_VERSION:-latest}"                                 # 与 json pnpmVersion 一致
PNPM_REGISTRY="${PNPM_REGISTRY:-https://registry.npmmirror.com/}"      # 与 json pnpmRegistry 一致(默认 npmmirror)
# pnpm 安装目录(用户级)
PNPM_HOME="${PNPM_HOME:-$HOME/.local/share/pnpm}"


echo "安装 Node.js 版本: ${NODE_VERSION} ..."
echo "用户: ${USERNAME}"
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

}

install_pnpm() {
    if [ "$PNPM_VERSION" = "none" ]; then
        echo "跳过 pnpm 安装"
        return 0
    fi

    . "${NVM_DIR}/nvm.sh"


    echo "安装 pnpm@${PNPM_VERSION} ..."
    npm install -g "pnpm@${PNPM_VERSION}"

    # 将 PNPM_HOME/bin 加入当前会话 PATH
    export PATH="${PNPM_HOME}/bin:${PATH}"
    pnpm config set registry "${PNPM_REGISTRY}"
    pnpm config set store-dir "${PNPM_HOME}/store"
    echo "当前 pnpm 版本: $(pnpm -v)"

}

updaterc() {
    # if [ "$UPDATE_RC" != "true" ]; then
    #     return 0
    # fi

    local nvm_init
    nvm_init="export NVM_DIR=\"${NVM_DIR}\"
[ -s \"\$NVM_DIR/nvm.sh\" ] && \. \"\$NVM_DIR/nvm.sh\"  # 加载 nvm
export PNPM_HOME=\"${PNPM_HOME}\"
export PATH=\"\${PNPM_HOME}/bin:\${PATH}\""

    # 用户级 bashrc
    local bashrc="$HOME/.bashrc"
    if [ -f "$bashrc" ]; then
        if ! grep -q "NVM setup" "$bashrc" 2>/dev/null; then
            printf '\n# NVM setup\n%s\n' "$nvm_init" >> "$bashrc"
            echo "已更新 $bashrc"
        fi
    else
        # printf '# NVM setup\n%s\n' "$nvm_init" > "$bashrc"
        echo "没有文件 $bashrc"
    fi

    # 用户级 zshrc
    local zshrc="$HOME/.zshrc"
    if [ -f "$zshrc" ]; then
        if ! grep -q "NVM setup" "$zshrc" 2>/dev/null; then
            printf '\n# NVM setup\n%s\n' "$nvm_init" >> "$zshrc"
            echo "已更新 $zshrc"
        fi
    else
        # printf '# NVM setup\n%s\n' "$nvm_init" > "$zshrc"
        echo "没有文件 $zshrc"
    fi
}



install_nvm_and_node
install_pnpm
updaterc


