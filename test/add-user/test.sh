#!/bin/bash

set -e

# Optional: Import test library
source dev-container-features-test-lib

# 默认(ubuntu:noble / debian:12):创建 vscode,uid/gid 1000,sudo NOPASSWD 生效
check "test-user-is-vscode" bash -c "test \"\$(whoami)\" = \"vscode\""
check "uid-1000" bash -c "test \"\$(id -u vscode)\" = \"1000\""
check "gid-1000" bash -c "test \"\$(id -g vscode)\" = \"1000\""
check "sudo-nopasswd" bash -c "sudo -n whoami | grep -q root"

# Report result
reportResults
