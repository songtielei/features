#!/bin/bash

set -e

# Optional: Import test library
source dev-container-features-test-lib

# 前置 add-user 创建 vscode(scenario remoteUser 指向),my-node 以 vscode 为目标用户安装;
# nvm/pnpm 位于 /home/vscode 且未入 PATH,断言中显式 source + 绝对路径
check "test-user-is-vscode" bash -c "test \"\$(whoami)\" = \"vscode\""
check "nvm" bash -c ". /home/vscode/.nvm/nvm.sh && nvm --version"
check "node" bash -c ". /home/vscode/.nvm/nvm.sh && node --version"
check "npm" bash -c ". /home/vscode/.nvm/nvm.sh && npm --version"
check "pnpm" bash -c ". /home/vscode/.nvm/nvm.sh && pnpm --version"
check "pnpm-registry-default" bash -c ". /home/vscode/.nvm/nvm.sh && pnpm config get registry | grep -q registry.npmmirror.com"

# Report result
reportResults
