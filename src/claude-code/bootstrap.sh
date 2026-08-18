#!/bin/bash
set -e

# Parse command line arguments
TARGET="$1"  # Optional target parameter

# Validate target if provided
if [[ -n "$TARGET" ]] && [[ ! "$TARGET" =~ ^(stable|latest|[0-9]+\.[0-9]+\.[0-9]+(-[^[:space:]]+)?)$ ]]; then
    echo "Usage: $0 [stable|latest|VERSION]" >&2
    exit 1
fi

# Check if pnpm is installed (assumed available per user request)
if ! command -v pnpm >/dev/null 2>&1; then
    echo "pnpm is required but not installed. Please install pnpm first." >&2
    exit 1
fi

# Determine package version for pnpm
if [[ -z "$TARGET" ]] || [[ "$TARGET" == "latest" ]] || [[ "$TARGET" == "stable" ]]; then
    PACKAGE="@anthropic-ai/claude-code@latest"
else
    PACKAGE="@anthropic-ai/claude-code@$TARGET"
fi

echo "Installing Claude Code via pnpm..."
# 查看全局安装的包路径
# pnpm root -g
CI=true pnpm install -g "$PACKAGE" --include=optional
INSTALL_DIR=$(pnpm list -g --depth=0 --json | grep -A 5 '"@anthropic-ai/claude-code"' | grep '"path"' | head -1 | sed -E 's/.*"path": "([^"]+)".*/\1/')
node "$INSTALL_DIR/install.cjs"

# Set up launcher and shell integration (pass target if provided)
echo "Setting up Claude Code..."
# claude install ${TARGET:+"$TARGET"}

echo ""
echo "✅ Installation complete!"
echo ""