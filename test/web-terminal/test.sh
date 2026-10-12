#!/bin/bash

set -e

# Optional: Import test library
source dev-container-features-test-lib

# 随包分发的静态二进制:装到系统路径、且能真的执行(静态链接或有依赖都能跑起来;
# 依赖缺失的文件会在这一条上失败)。不钉具体版本号——升级 ttyd 是改仓里的文件 +
# bump feature 版本,版本名写进断言只会在每次升级时制造无谓的维护动作。
check "ttyd-installed" bash -c "test -x /usr/local/bin/ttyd"
check "ttyd-runs" bash -c "ttyd --version | grep -q '^ttyd version'"

# Report result
reportResults
