#!/bin/sh
#-------------------------------------------------------------------------------------------------------------------------
# Copyright (c) Microsoft Corporation. All rights reserved.
# Licensed under the MIT License. See https://github.com/devcontainers/features/blob/main/LICENSE for license information.
#-------------------------------------------------------------------------------------------------------------------------
#
# Docs: https://github.com/devcontainers/features/tree/main/src/common-utils
# Maintainer: The Dev Container spec maintainers
#
# 入口脚本职责:root 检查 + Alpine 准备 bash + 委派 main.sh。
# options 解析全部在 main.sh(唯一消费方);选项目前经 CLI 以环境变量注入,
# install.sh 无需重复解析(历史重复解析段与 USER_UID="${UID:-...}" 笔误已随本文件瘦身移除)。

set -e

if [ "$(id -u)" -ne 0 ]; then
    echo -e 'Script must be run as root. Use sudo, su, or add "USER root" to your Dockerfile before running this script.'
    exit 1
fi

# If we're using Alpine, install bash before executing
. /etc/os-release
if [ "${ID}" = "alpine" ]; then
    apk add --no-cache bash
fi
if [ "${ID}" = "azurelinux" ]; then
    tdnf install -y curl git
fi
exec /bin/bash "$(dirname $0)/main.sh" "$@"
exit $?
