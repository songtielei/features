#!/bin/bash
# install.sh - my-node 入口脚本
# 职责:读取 feature options(devcontainer CLI 以「option key 去分隔符大写」注入),
# 统一以 env 前缀穿透 su 边界,由目标用户执行 bootstrap.sh。
# 默认值与 devcontainer-feature.json 保持一致(json 为唯一权威源)。

set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
    echo "错误:此脚本必须以 root 用户执行。" >&2
    exit 1
fi

# 目标用户:json username option > _REMOTE_USER(devcontainer 注入)> vscode
USERNAME="${USERNAME:-${_REMOTE_USER:-vscode}}"
BOOTSTRAP_SCRIPT="$(pwd)/bootstrap.sh"

# 单引号包裹并转义值内单引号(供 su 命令串使用,防注入)
sq() {
    local s="$1"
    s="${s//\'/\'\\\'\'}"
    printf "'%s'" "$s"
}

# ---- 读取 options(脚本默认 = json 默认)----
VERSION="${VERSION:-}"                                            # version → 位置参数
NVM_VERSION="${NVMVERSION:-0.40.5}"                               # nvmVersion
PNPM_VERSION="${PNPMVERSION:-latest}"                             # pnpmVersion
NVM_REPO_URL="${NVMREPOURL:-https://gitee.com/songtielei/nvm}"    # nvmRepoUrl(默认 gitee 镜像)
PNPM_REGISTRY="${PNPMREGISTRY:-https://registry.npmmirror.com/}"  # pnpmRegistry(默认 npmmirror)

# ---- 组穿透前缀(su - 启动 login shell 会重置环境,选项全部显式传递)----
ENV_PREFIX="NVM_VERSION=$(sq "$NVM_VERSION") PNPM_VERSION=$(sq "$PNPM_VERSION")"
ENV_PREFIX="${ENV_PREFIX} NVM_REPO_URL=$(sq "$NVM_REPO_URL") PNPM_REGISTRY=$(sq "$PNPM_REGISTRY")"

# nvmInstallPath:空 = 目标用户默认 ~/.nvm,不传 NVM_DIR
if [ -n "${NVMINSTALLPATH:-}" ]; then
    ENV_PREFIX="${ENV_PREFIX} NVM_DIR=$(sq "$NVMINSTALLPATH")"
fi

# bootstrap 以目标用户身份执行;node 版本以位置参数传递(空 = bootstrap 默认 v22.13)
su - "$USERNAME" -c "${ENV_PREFIX} bash $(sq "$BOOTSTRAP_SCRIPT") $(sq "$VERSION")"

echo "Done!"
