#!/usr/bin/env bash

set -e

# Get the remote user's home directory
_REMOTE_USER_HOME="$(getent passwd "$_REMOTE_USER" | cut -d: -f6)"
export _REMOTE_USER_HOME

# Resolve the absolute path to bootstrap script
BOOTSTRAP_SCRIPT="$(pwd)/bootstrap.sh"

# Run bootstrap as the target user so that ~/.claude/, ~/.local/bin/claude,
# and ~/.local/share/claude/ are owned by the right user.
su - "$_REMOTE_USER" -c "bash '${BOOTSTRAP_SCRIPT}' '${VERSION}'"

echo 'Done!'
