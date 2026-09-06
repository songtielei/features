#!/bin/bash

set -e

# Optional: Import test library
source dev-container-features-test-lib

# 前置:my-node 提供 pnpm;claude-code 经 pnpm 安装 @anthropic-ai/claude-code
# 并运行 install.cjs(需访问 npm registry,网络依赖:CI 无法访问 npm 官方源时本场景红,
# 见 test-all.yaml 矩阵注释)
check "test-user-is-vscode" bash -c "test \"\$(whoami)\" = \"vscode\""
check "pnpm-prereq" bash -c ". /home/vscode/.nvm/nvm.sh && pnpm --version"
check "claude-binary" bash -c "test -x /home/vscode/.local/bin/claude"

# Report result
reportResults
