#!/usr/bin/env bash

set -e

export OSH_REPOSITORY="https://gitee.com/songtielei/oh-my-bash"
INSTALL="https://raw.giteeusercontent.com/songtielei/oh-my-bash/raw/master/tools/install.sh"

# Download to temp file, then run as target user (su -c uses sh, avoid <() syntax)
TMP_SCRIPT="$(mktemp)"
curl -fsSL "${INSTALL}" -o "${TMP_SCRIPT}"
chown "$_REMOTE_USER" "${TMP_SCRIPT}"
su - "$_REMOTE_USER" -c "bash '${TMP_SCRIPT}' --unattended"
rm -f "${TMP_SCRIPT}"

echo 'Done!'
