#!/usr/bin/env bash
#-------------------------------------------------------------------------------------------------------------
# Copyright (c) Microsoft Corporation. All rights reserved.
# Licensed under the MIT License.
#-------------------------------------------------------------------------------------------------------------
#

# 创建非 root 用户并配置 sudo（无密码）
# 使用环境变量设置参数，若未设置则使用默认值
# 用法：以 root 运行，可设置 USERNAME, USER_UID, USER_GID

set -e  # 遇到错误即退出

# 默认值
USERNAME="${USERNAME:-vscode}"
USER_UID="${USER_UID:-1000}"
USER_GID="${USER_GID:-$USER_UID}"

# 检查是否以 root 运行
if [[ $EUID -ne 0 ]]; then
    echo "错误：此脚本必须以 root 权限运行" >&2
    exit 1
fi

# 创建用户组（若 GID 已存在且组名不匹配则报错）
if ! getent group "$USER_GID" >/dev/null 2>&1; then
    groupadd --gid "$USER_GID" "$USERNAME"
else
    existing_group=$(getent group "$USER_GID" | cut -d: -f1)
    if [[ "$existing_group" != "$USERNAME" ]]; then
        echo "错误：GID $USER_GID 已存在且组名为 '$existing_group'，与期望的 '$USERNAME' 不一致" >&2
        exit 1
    fi
    echo "组 $USERNAME (GID $USER_GID) 已存在，跳过创建"
fi

# 创建用户（若用户名已存在则跳过）
if ! id -u "$USERNAME" >/dev/null 2>&1; then
    useradd --uid "$USER_UID" --gid "$USER_GID" -m "$USERNAME"
    echo "用户 $USERNAME (UID $USER_UID, GID $USER_GID) 创建成功"
else
    echo "用户 $USERNAME 已存在，跳过创建"
fi

# 配置 sudoers（无密码）
mkdir -p /etc/sudoers.d
SUDOERS_FILE="/etc/sudoers.d/$USERNAME"
echo "$USERNAME ALL=(root) NOPASSWD:ALL" > "$SUDOERS_FILE"
chmod 0440 "$SUDOERS_FILE"
# 可选：检查语法（若 visudo 支持 -f）
if command -v visudo >/dev/null 2>&1; then
    visudo -c -f "$SUDOERS_FILE" 2>/dev/null || echo "警告：sudoers 语法检查失败，请手动验证" >&2
fi
echo "sudo 权限已配置（无密码）"