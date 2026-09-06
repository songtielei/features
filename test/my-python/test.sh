#!/bin/bash

set -e

# Optional: Import test library
source dev-container-features-test-lib

# 前置 add-user 创建 vscode;uv/ansible/工具经 pipx 装在 /home/vscode/.local/bin,
# python 运行环境在 ~/.venv(scenario remoteUser=vscode,可直接访问)
check "test-user-is-vscode" bash -c "test \"\$(whoami)\" = \"vscode\""
check "uv" bash -c "/home/vscode/.local/bin/uv --version"
check "ansible-version" bash -c "/home/vscode/.local/bin/ansible --version | grep -q '12.3.0'"
check "python-version" bash -c "/home/vscode/.venv/bin/python --version | grep -q '3.12.9'"
check "tool-black" bash -c "/home/vscode/.local/bin/black --version"
check "tool-pylint" bash -c "/home/vscode/.local/bin/pylint --version"

# Report result
reportResults
