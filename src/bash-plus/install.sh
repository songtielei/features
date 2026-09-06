#!/usr/bin/env bash

set -e

# Options(devcontainer CLI 以「option key 去分隔符大写」注入;默认与 json 一致)
USERNAME="${USERNAME:-vscode}"                                        # json username
OSH_REPOSITORY="${OHMYBASHREPO:-https://gitee.com/songtielei/oh-my-bash}"                       # json ohMyBashRepo
INSTALL="${OHMYBASHINSTALLSCRIPT:-https://raw.giteeusercontent.com/songtielei/oh-my-bash/raw/master/tools/install.sh}"  # json ohMyBashInstallScript

# 单引号包裹并转义值内单引号(供 su 命令串使用,防注入)
sq() {
    local s="$1"
    s="${s//\'/\'\\\'\'}"
    printf "'%s'" "$s"
}

# Download to temp file, then run as target user (su -c uses sh, avoid <() syntax)
TMP_SCRIPT="$(mktemp)"
curl -fsSL "${INSTALL}" -o "${TMP_SCRIPT}"
chown "$USERNAME" "${TMP_SCRIPT}"
# su - 会重置环境:OSH_REPOSITORY 以 env 前缀显式传入
su - "$USERNAME" -c "OSH_REPOSITORY=$(sq "$OSH_REPOSITORY") bash $(sq "$TMP_SCRIPT") --unattended"
rm -f "${TMP_SCRIPT}"

echo 'Done!'
