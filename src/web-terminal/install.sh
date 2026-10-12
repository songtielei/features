#!/usr/bin/env bash
# install.sh - web-terminal 入口脚本
# 职责:把**随 feature 一起分发**的 ttyd 静态二进制装到 /usr/local/bin。
#
# 不下载、不装包:二进制就在本目录里(来源与校验和见 NOTES.md)。构建机在内网、
# 出网不稳时这仍是确定的——安装这一步没有任何外部依赖。
#
# 只装二进制:不起服务、不声明 entrypoint、不声明端口——容器怎么起(端口、运行用户、
# 工作目录)由消费者(平台渲染的 compose)决定。

set -e

if [ "$(id -u)" -ne 0 ]; then
    echo "错误:此脚本必须以 root 用户执行。" >&2
    exit 1
fi

# devcontainer CLI 在 feature 目录内执行本脚本(实测:`chmod +x ./install.sh && ./install.sh`),
# 所以同级文件用 $(pwd) 定位——与 claude-code / my-node 取 bootstrap.sh 同一约定。
FEATURE_DIR="$(pwd)"

case "$(uname -m)" in
    x86_64 | amd64)
        ASSET="ttyd.x86_64"
        ;;
    aarch64 | arm64)
        ASSET="ttyd.aarch64"
        ;;
    *)
        echo "错误:不支持的架构 $(uname -m);本 feature 只带 x86_64 与 aarch64 的静态二进制。" >&2
        exit 1
        ;;
esac

if [ ! -f "${FEATURE_DIR}/${ASSET}" ]; then
    echo "错误:feature 目录里没有 ${ASSET}(该架构的二进制未随包分发)。" >&2
    exit 1
fi

cp "${FEATURE_DIR}/${ASSET}" /usr/local/bin/ttyd
chmod 0755 /usr/local/bin/ttyd

# 自检:文件损坏或架构不对时在这里失败,而不是等到容器起不来
if ! ttyd --version; then
    echo "错误:ttyd 自检失败(${ASSET})。" >&2
    exit 1
fi

echo "Done!"
