#!/bin/bash

set -e

# Optional: Import test library
source dev-container-features-test-lib

# 前置 add-user 创建 vscode;oh-my-bash 以 vscode 安装到 /home/vscode/.oh-my-bash
# 并在 .bashrc 中挂载(下载源为 gitee/giteeusercontent,需出网,CI 不可达时此处红)
check "test-user-is-vscode" bash -c "test \"\$(whoami)\" = \"vscode\""
check "oh-my-bash-dir" bash -c "test -d /home/vscode/.oh-my-bash"
check "oh-my-bash-rc" bash -c "grep -q oh-my-bash /home/vscode/.bashrc"

# Report result
reportResults
