#!/bin/bash

set -e

# Optional: Import test library
source dev-container-features-test-lib

# custom_ids 场景:userUid/userGid 覆写为 1001
check "uid-1001" bash -c "test \"\$(id -u vscode)\" = \"1001\""
check "gid-1001" bash -c "test \"\$(id -g vscode)\" = \"1001\""

# Report result
reportResults
